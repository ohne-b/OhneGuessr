//go:build !windows

package discordpresence

import (
	"context"
	"net"
	"os"
	"path/filepath"
	"runtime"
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
	conn, err := dialer.DialContext(ctx, "unix", filepath.Join(dir, name))
	if err == nil || runtime.GOOS != "linux" || dir != os.Getenv("XDG_RUNTIME_DIR") {
		return conn, err
	}
	// Packaged Discord clients expose their sockets beneath the user's runtime directory.
	for _, subdir := range []string{"app/com.discordapp.Discord", "snap.discord"} {
		conn, err = dialer.DialContext(ctx, "unix", filepath.Join(dir, subdir, name))
		if err == nil {
			return conn, nil
		}
	}
	return nil, err
}
