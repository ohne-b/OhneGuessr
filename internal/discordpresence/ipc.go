package discordpresence

import (
	"context"
	"encoding/binary"
	"encoding/json"
	"errors"
	"io"
	"net"
	"strconv"
	"time"
)

const (
	opHandshake = 0
	opFrame     = 1
	opPing      = 3
	opPong      = 4
	ipcTimeout  = 2 * time.Second
)

func dialDiscord(ctx context.Context) (net.Conn, error) {
	var err error
	for i := range 10 {
		if ctx.Err() != nil {
			return nil, ctx.Err()
		}
		var conn net.Conn
		conn, err = dialEndpoint(ctx, "discord-ipc-"+strconv.Itoa(i))
		if err == nil {
			return conn, nil
		}
	}
	return nil, err
}

func writeFrame(conn net.Conn, op uint32, payload []byte) error {
	frame := make([]byte, 8, 8+len(payload))
	binary.LittleEndian.PutUint32(frame, op)
	binary.LittleEndian.PutUint32(frame[4:], uint32(len(payload)))
	if err := conn.SetWriteDeadline(time.Now().Add(ipcTimeout)); err != nil {
		return err
	}
	_, err := conn.Write(append(frame, payload...))
	return err
}

func readEvent(conn net.Conn) (string, error) {
	for {
		var header [8]byte
		if _, err := io.ReadFull(conn, header[:]); err != nil {
			return "", err
		}
		size := binary.LittleEndian.Uint32(header[4:])
		if size > 64<<10 {
			return "", errors.New("oversized Discord IPC frame")
		}
		payload := make([]byte, size)
		if _, err := io.ReadFull(conn, payload); err != nil {
			return "", err
		}
		switch binary.LittleEndian.Uint32(header[:]) {
		case opPing:
			if err := writeFrame(conn, opPong, payload); err != nil {
				return "", err
			}
		case opFrame:
			var event struct{ Evt string }
			if err := json.Unmarshal(payload, &event); err != nil {
				return "", err
			}
			if event.Evt == "ERROR" {
				return "", errors.New("Discord rejected the RPC request")
			}
			return event.Evt, nil
		default:
			return "", errors.New("Discord closed the IPC session")
		}
	}
}

func handshake(conn net.Conn) error {
	if err := conn.SetReadDeadline(time.Now().Add(ipcTimeout)); err != nil {
		return err
	}
	if err := writeFrame(conn, opHandshake, []byte(`{"v":1,"client_id":"`+applicationID+`"}`)); err != nil {
		return err
	}
	event, err := readEvent(conn)
	if err != nil {
		return err
	}
	if event != "READY" {
		return errors.New("expected Discord READY")
	}
	return conn.SetReadDeadline(time.Time{})
}
