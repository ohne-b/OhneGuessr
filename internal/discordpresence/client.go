package discordpresence

import (
	"context"
	"net"
	"sync"
	"time"
)

type Client struct {
	mu      sync.Mutex
	desired Activity
	changed chan struct{}
	cancel  context.CancelFunc
	done    chan struct{}
}

func New() *Client { return newClient(dialDiscord, 15*time.Second) }

func newClient(dial func(context.Context) (net.Conn, error), retry time.Duration) *Client {
	ctx, cancel := context.WithCancel(context.Background())
	c := &Client{changed: make(chan struct{}, 1), cancel: cancel, done: make(chan struct{})}
	go c.run(ctx, dial, retry)
	return c
}

func (c *Client) Set(activity Activity) {
	c.mu.Lock()
	defer c.mu.Unlock()
	if c.desired == activity {
		return
	}
	c.desired = activity
	select {
	case c.changed <- struct{}{}:
	default:
	}
}

func (c *Client) current() Activity {
	c.mu.Lock()
	defer c.mu.Unlock()
	return c.desired
}

func (c *Client) Close() {
	c.cancel()
	<-c.done
}

func (c *Client) run(ctx context.Context, dial func(context.Context) (net.Conn, error), retry time.Duration) {
	defer close(c.done)
	for ctx.Err() == nil {
		if c.current() == (Activity{}) {
			select {
			case <-ctx.Done():
			case <-c.changed:
			}
			continue
		}
		attempt, cancel := context.WithTimeout(ctx, ipcTimeout)
		conn, err := dial(attempt)
		cancel()
		if err == nil {
			err = c.session(ctx, conn)
		}
		if err != nil {
			select {
			case <-ctx.Done():
			case <-time.After(retry):
			}
		}
	}
}

func (c *Client) session(ctx context.Context, conn net.Conn) error {
	defer conn.Close()
	stopClose := context.AfterFunc(ctx, func() { conn.Close() })
	defer stopClose()
	if err := handshake(conn); err != nil {
		return err
	}
	// Discord can ping or disconnect even when the game state stays the same.
	disconnected := make(chan error, 1)
	go func() {
		for {
			if _, err := readEvent(conn); err != nil {
				disconnected <- err
				return
			}
		}
	}()

	var last Activity
	for nonce := 1; ; nonce++ {
		next := c.current()
		if next != last {
			payload, err := next.command(nonce)
			if err != nil {
				return err
			}
			if err := writeFrame(conn, opFrame, payload); err != nil {
				return err
			}
			last = next
		}
		if next == (Activity{}) {
			return nil
		}
		select {
		case <-ctx.Done():
			return ctx.Err()
		case err := <-disconnected:
			return err
		case <-c.changed:
		}
	}
}
