package desktop

import (
	"testing"

	"github.com/ohne-b/OhneGuessr/internal/discordpresence"
)

func TestDiscordGameTransitions(t *testing.T) {
	var shown discordpresence.Activity
	d := DesktopService{publishPresence: func(a discordpresence.Activity) { shown = a }}
	expect := func(want discordpresence.Activity) {
		t.Helper()
		if shown != want {
			t.Fatalf("published %+v, want %+v", shown, want)
		}
	}
	const id = "private map name"
	hidden := discordpresence.Activity{}
	d.SetDiscordSharing(true)
	expect(discordpresence.Menu())
	d.setGameTargetLocked(id, gameURL(id, "country-streak"))
	expect(hidden)
	d.SetDiscordGame(id, "country-streak", "", 8)
	expect(discordpresence.Game("country-streak", "", 8))
	d.SetDiscordSharing(false)
	expect(hidden)
	d.SetDiscordGame(id, "country-streak", "", 0)
	expect(hidden)
	d.SetDiscordSharing(true)
	expect(discordpresence.Game("country-streak", "", 0))

	for _, target := range []string{gameURL(id, "") + "&party=private", "/?view=game&challenge=private"} {
		d.setGameTargetLocked(id, target)
		d.SetDiscordGame(id, "country-streak", "", 9)
		d.SetDiscordGame(id, "", "moving", -1)
		expect(hidden)
	}
	d.setGameTargetLocked(id, gameURL(id, ""))
	d.SetDiscordGame(id, "", "nm", -1)
	expect(discordpresence.Game("", "nm", -1))
	d.setGameTargetLocked("", "")
	d.SetDiscordGame(id, "", "moving", -1)
	expect(discordpresence.Menu())
}
