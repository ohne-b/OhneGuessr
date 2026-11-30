//go:build !windows

package discordpresence

import (
	"context"
	"net"
	"os"
	"path/filepath"
)

func dialEndpoint(ctx context.Context, name string) (net.Conn, error) {
	dir := "/tmp"
	for _, key := range []string{"XDG_RUNTIME_DIR", "TMPDIR", "TMP", "TEMP"} {
		if value := os.Getenv(key); value != "" {
			dir = value
			break
		}
	}
	var dialer net.Dialer
	return dialer.DialContext(ctx, "unix", filepath.Join(dir, name))
}
