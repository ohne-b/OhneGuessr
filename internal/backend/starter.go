package backend

import (
	"compress/gzip"
	_ "embed"
	"errors"
	"io"
	"os"
	"path/filepath"
	"strings"

	"github.com/ohne-b/OhneGuessr/internal/mapfile"
)

//go:embed a-generated-world.json.gz
var starterWorldGzip string

const starterMapHeader = `{
  "attribution": "Road metadata © OpenStreetMap contributors (https://www.openstreetmap.org/copyright), licensed under ODbL 1.0 (https://opendatacommons.org/licenses/odbl/1-0/).",
  "customCoordinates": `

func createStarterLibrary(dir string) error {
	parent := filepath.Dir(dir)
	if err := os.MkdirAll(parent, 0o755); err != nil {
		return err
	}
	// Publish the map and its index together, including on simultaneous first launches.
	staging, err := os.MkdirTemp(parent, ".ohneguessr-maps-*")
	if err != nil {
		return err
	}
	defer os.RemoveAll(staging)

	reader, err := gzip.NewReader(strings.NewReader(starterWorldGzip))
	if err != nil {
		return err
	}
	defer reader.Close()
	entry := mapEntry{ID: "a-generated-world", Name: "A Generated World", File: "a-generated-world.json", Count: 99931}
	file, err := os.Create(filepath.Join(staging, entry.File))
	if err != nil {
		return err
	}
	_, copyErr := io.Copy(file, io.MultiReader(strings.NewReader(starterMapHeader), reader, strings.NewReader("}\n")))
	if err := errors.Join(copyErr, file.Close()); err != nil {
		return err
	}
	manifest := emptyManifest()
	manifest.Maps = append(manifest.Maps, entry)
	if err := mapfile.WriteJSON(filepath.Join(staging, manifestName), manifest, 0o644); err != nil {
		return err
	}
	if err := os.Rename(staging, dir); err != nil {
		if info, statErr := os.Stat(dir); statErr == nil && info.IsDir() {
			return nil // Another launch created the library first.
		}
		return err
	}
	return nil
}
