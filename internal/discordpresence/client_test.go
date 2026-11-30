package discordpresence

import (
	"context"
	"encoding/binary"
	"encoding/json"
	"errors"
	"io"
	"net"
	"os"
	"reflect"
	"testing"
	"time"
)

func receive(t *testing.T, conn net.Conn, opcode uint32) []byte {
	t.Helper()
	conn.SetDeadline(time.Now().Add(3 * time.Second))
	var header [8]byte
	if _, err := io.ReadFull(conn, header[:]); err != nil {
		t.Fatal(err)
	}
	if op := binary.LittleEndian.Uint32(header[:]); op != opcode {
		t.Fatalf("opcode %d, want %d", op, opcode)
	}
	size := binary.LittleEndian.Uint32(header[4:])
	if size > 64<<10 {
		t.Fatalf("invalid size %d", size)
	}
	payload := make([]byte, size)
	if _, err := io.ReadFull(conn, payload); err != nil {
		t.Fatal(err)
	}
	return payload
}

func expectActivity(t *testing.T, conn net.Conn, details, state string) {
	t.Helper()
	var command struct {
		Cmd   string
		Nonce string
		Args  struct {
			PID      int
			Activity map[string]any
		}
	}
	if err := json.Unmarshal(receive(t, conn, opFrame), &command); err != nil {
		t.Fatal(err)
	}
	if command.Cmd != "SET_ACTIVITY" || command.Nonce == "" || command.Args.PID != os.Getpid() {
		t.Fatalf("unexpected command %+v", command)
	}
	var want map[string]any
	if details != "" {
		want = map[string]any{
			"type": float64(0), "details": details,
			"assets":  map[string]any{"large_image": "ohneguessr-icon", "large_text": "OhneGuessr"},
			"buttons": []any{map[string]any{"label": "Free Download", "url": "https://ohne-b.github.io/OhneGuessr/download/"}},
		}
		if state != "" {
			want["state"] = state
		}
	}
	if !reflect.DeepEqual(command.Args.Activity, want) {
		t.Fatalf("activity %+v, want %+v", command.Args.Activity, want)
	}
}

func TestDiscordLifecycle(t *testing.T) {
	connections := make(chan net.Conn)
	first := true
	client := newClient(func(ctx context.Context) (net.Conn, error) {
		if first {
			first = false
			return nil, errors.New("Discord is offline")
		}
		local, remote := net.Pipe()
		select {
		case connections <- remote:
			return local, nil
		case <-ctx.Done():
			local.Close()
			remote.Close()
			return nil, ctx.Err()
		}
	}, time.Millisecond)
	t.Cleanup(client.Close)
	connect := func() net.Conn {
		t.Helper()
		select {
		case conn := <-connections:
			t.Cleanup(func() { conn.Close() })
			if got := string(receive(t, conn, opHandshake)); got != `{"v":1,"client_id":"1541546204486439092"}` {
				t.Fatalf("handshake %s", got)
			}
			if err := writeFrame(conn, opFrame, []byte(`{"cmd":"DISPATCH","evt":"READY"}`)); err != nil {
				t.Fatal(err)
			}
			return conn
		case <-time.After(3 * time.Second):
			t.Fatal("missing connection")
			return nil
		}
	}

	client.Set(Menu())
	conn := connect()
	expectActivity(t, conn, "In menu", "")
	if err := writeFrame(conn, opPing, []byte("ping")); err != nil {
		t.Fatal(err)
	}
	if got := string(receive(t, conn, opPong)); got != "ping" {
		t.Fatalf("pong %q", got)
	}
	for movement, label := range map[string]string{"moving": "Moving", "nm": "NM", "nmpz": "NMPZ"} {
		client.Set(Game("", movement, -1))
		expectActivity(t, conn, "Playing", label)
	}
	client.Set(Game("country-streak", "", 8))
	expectActivity(t, conn, "Country Streak: 8", "")
	conn.Close()
	conn = connect()
	expectActivity(t, conn, "Country Streak: 8", "")
	client.Set(Game("country-streak", "", 0))
	expectActivity(t, conn, "Country Streak: 0", "")
	client.Set(Activity{})
	expectActivity(t, conn, "", "")
	if _, err := conn.Read(make([]byte, 1)); !errors.Is(err, io.EOF) {
		t.Fatalf("hidden activity left connection open: %v", err)
	}
}
