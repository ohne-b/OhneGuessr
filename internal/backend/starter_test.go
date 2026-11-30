package backend

import (
	"encoding/json"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"testing"
)

func TestStarterMapFirstLaunchAndRemoval(t *testing.T) {
	dataDir := t.TempDir()
	app, err := New(dataDir)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = app.Shutdown(t.Context()) })
	maps := storageManifest(t, app.maps).Maps
	if len(maps) != 1 || maps[0].Name != "A Generated World" || len(maps[0].Source) != 0 {
		t.Fatalf("new library = %+v", maps)
	}
	raw, err := os.ReadFile(filepath.Join(app.maps.dir, maps[0].File))
	if err != nil {
		t.Fatal(err)
	}
	var metadata struct{ Attribution string }
	if err := json.Unmarshal(raw, &metadata); err != nil || !strings.Contains(metadata.Attribution, "OpenStreetMap contributors") ||
		!strings.Contains(metadata.Attribution, "https://opendatacommons.org/licenses/odbl/1-0/") {
		t.Fatalf("starter map attribution = %q, %v", metadata.Attribution, err)
	}
	endpoint := "/api/maps/" + maps[0].ID
	response := perform(app.Handler(), localRequest(http.MethodPost, endpoint+"/rounds", `{"count":5}`))
	var sample mapSample
	if response.Code != http.StatusOK || json.Unmarshal(response.Body.Bytes(), &sample) != nil ||
		len(sample.Locations) != 5 || sample.LocationCount != maps[0].Count {
		t.Fatalf("starter rounds: %d %s", response.Code, response.Body.String())
	}
	response = perform(app.Handler(), localRequest(http.MethodDelete, endpoint, ""))
	if response.Code != http.StatusOK {
		t.Fatalf("delete starter: %d %s", response.Code, response.Body.String())
	}
	if err := app.Shutdown(t.Context()); err != nil {
		t.Fatal(err)
	}
	reopened, err := New(dataDir)
	if err != nil {
		t.Fatal(err)
	}
	defer reopened.Shutdown(t.Context())
	files, err := os.ReadDir(filepath.Join(dataDir, "maps"))
	if err != nil || len(files) != 1 || files[0].Name() != manifestName || len(storageManifest(t, reopened.maps).Maps) != 0 {
		t.Fatalf("library after deletion and restart: %v, %v", files, err)
	}
}

func TestConcurrentStarterLibraryCreation(t *testing.T) {
	dir := filepath.Join(t.TempDir(), "maps")
	var launches sync.WaitGroup
	for range 2 {
		launches.Go(func() {
			store, err := newMapStore(dir)
			if err != nil {
				t.Error(err)
				return
			}
			defer store.Close()
			manifest, err := store.loadManifestLocked()
			if err != nil || len(manifest.Maps) != 1 {
				t.Errorf("incomplete starter library: %+v, %v", manifest, err)
			}
		})
	}
	launches.Wait()
}
