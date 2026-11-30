package discordpresence

import (
	"net"
	"os"
	"path/filepath"
	"testing"
)

func TestLinuxDiscordSockets(t *testing.T) {
	dir := t.TempDir()
	t.Setenv("XDG_RUNTIME_DIR", dir)
	for _, subdir := range []string{"", "app/com.discordapp.Discord", "snap.discord"} {
		path := filepath.Join(dir, subdir, "discord-ipc-1")
		if err := os.MkdirAll(filepath.Dir(path), 0o700); err != nil {
			t.Fatal(err)
		}
		listener, err := net.Listen("unix", path)
		if err != nil {
			t.Fatal(err)
		}
		conn, err := dialDiscord(t.Context())
		listener.Close()
		if err != nil {
			t.Fatalf("dial %s: %v", path, err)
		}
		conn.Close()
	}
}
