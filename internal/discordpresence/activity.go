// Package discordpresence publishes a small, fixed set of activities to the local Discord client.
package discordpresence

import (
	"encoding/json"
	"os"
	"strconv"
)

const applicationID = "1541546204486439092"

type Activity struct {
	details string
	state   string
}

func Menu() Activity { return Activity{details: "In menu"} }

func Game(mode, movement string, streak int) Activity {
	switch mode {
	case "":
		switch movement {
		case "moving":
			return Activity{"Playing", "Moving"}
		case "nm":
			return Activity{"Playing", "NM"}
		case "nmpz":
			return Activity{"Playing", "NMPZ"}
		}
	case "country-streak":
		if streak >= 0 {
			return Activity{details: "Country Streak: " + strconv.Itoa(streak)}
		}
	}
	return Activity{}
}

func (a Activity) command(nonce int) ([]byte, error) {
	var activity map[string]any
	if a.details != "" {
		activity = map[string]any{
			"type": 0, "details": a.details,
			"assets":  map[string]string{"large_image": "ohneguessr-icon", "large_text": "OhneGuessr"},
			"buttons": []map[string]string{{"label": "Free Download", "url": "https://ohne-b.github.io/OhneGuessr/download/"}},
		}
		if a.state != "" {
			activity["state"] = a.state
		}
	}
	return json.Marshal(map[string]any{
		"cmd": "SET_ACTIVITY", "nonce": strconv.Itoa(nonce),
		"args": map[string]any{"pid": os.Getpid(), "activity": activity},
	})
}
