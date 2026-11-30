package desktop

import "github.com/ohne-b/OhneGuessr/internal/discordpresence"

func (d *DesktopService) SetDiscordSharing(enabled bool) {
	d.mu.Lock()
	defer d.mu.Unlock()
	d.discordSharing = enabled
	d.publishDiscordLocked()
}

func (d *DesktopService) SetDiscordGame(mapID, mode, movement string, streak int) {
	d.mu.Lock()
	defer d.mu.Unlock()
	// A previous renderer can still report while its window navigates to a private game.
	if mapID == "" || d.gameTarget != gameURL(mapID, mode) {
		return
	}
	d.gameActivity = discordpresence.Game(mode, movement, streak)
	d.publishDiscordLocked()
}

func (d *DesktopService) setGameTargetLocked(mapID, target string) {
	d.gameMap, d.gameTarget = mapID, target
	d.gameActivity = discordpresence.Activity{}
	d.publishDiscordLocked()
}

func (d *DesktopService) publishDiscordLocked() {
	activity := d.gameActivity
	if !d.discordSharing {
		activity = discordpresence.Activity{}
	} else if d.gameTarget == "" {
		activity = discordpresence.Menu()
	}
	d.publishPresence(activity)
}
