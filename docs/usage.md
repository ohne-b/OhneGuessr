# Maps, games and controls

## Start a game

New libraries start with **A Generated World**, a map you can play, move, rename
or delete like any other local map.

Import a JSON map with the **+** button in Maps, or drop the file onto the library.
Select a folder before importing if you want the map placed there. Use **New
folder**, drag-and-drop or **Move to** to organise it later.

Choose your round count, timer, movement and scoring under **Game**, then play a
map. **Moving** allows travel through Street View. **NM** allows looking around
and zooming without moving; **NMPZ** fixes the view. **World** scoring uses a fixed
distance scale; **Country** scales it to the selected map's extent.

Click the guess map to place a marker and press Space to submit. Space also
continues after a result and starts another game from the final screen.

Deleting a local map or folder removes its JSON files permanently. Use **Export
all maps** first if you might need them again. The ZIP keeps the folder structure;
extract it before importing the JSON files. It does not include settings or API keys.
Use the launcher to manage maps: files added or moved in its data folder outside
the app are not picked up automatically.

Imports accept a JSON array or an object with `customCoordinates`. Each location
needs numeric `lat` and `lng`; panorama ID and view direction are optional.
See [File formats](architecture.md#file-formats) for examples.

## Controls

Change gameplay shortcuts under **Controls** in the launcher. Defaults:

| Input | Action |
| --- | --- |
| Space | Submit, continue or start another game |
| E / Q | Zoom in / out |
| N | Face north; press again to look down |
| R | Reset the view; return to the start in Moving |
| Up / Down | Jump about 100 m forward / backward in Moving |
| C | Set or return to a checkpoint |
| Hold V / Hold B | Peek at the checkpoint / look behind |
| M / F | Pin the expanded map / toggle fullscreen map |
| 1–5 | Change expanded map size |
| F11 | Toggle game-window fullscreen |
| H / Esc | Hide the interface / focus the launcher |
| Shift + click map | Place and submit a guess |
| Double-click map | Toggle fullscreen map |

**Place guess at map center** and **Open actual Street View** have no default key.

## Game modes

Enable these under **Plugins**, then use their actions beside a map.

**Country Streak:** the flag action starts a streak game. Guess the correct
country to extend the streak; a wrong guess or timeout resets it. Current and
best streaks are saved locally.

**Challenges:** finish a game and choose **Create challenge** to save a `.ohne`
file. It keeps the same rounds, movement, timer and scoring rules, plus your
guesses for comparison. Send it to a friend; they can open it with Maps **+** or
drop it onto the library. Challenge files are played directly, without adding a map.

**Local Party:** choose **Host local party** beside a map. Players on the same
network open the lobby link or scan its QR code, then choose a name and colour.
Up to 16 players can join. Everyone watches Street View on the host's screen and
guesses on their own phone or browser. Start when everyone is in the lobby.

## Map sync

### Map Making App

1. Create a key at [map-making.app/keys](https://map-making.app/keys).
2. Enable **Map Making App Sync** under Plugins.
3. Save the key in its settings beside Maps. The first sync starts immediately;
   use **Sync now** for later updates.

Only active, non-empty location maps are downloaded; archived maps are skipped.
Failed downloads keep the last good copy. A name or folder you choose in the
launcher is kept on later syncs. You can play and organise maps during a sync.

### Learnable Meta

1. Give a personal map a unique **GeoGuessr ID** at
   [Learnable Meta](https://learnablemeta.com/personal).
2. Create an [API token](https://learnablemeta.com/profile/token).
3. Enable **Learnable Meta** under Plugins and save the key beside Maps.
4. Add a local name and that map ID. The map downloads immediately.

Use **Sync now** to refresh it. Clues appear after each round on Learnable Meta
maps. Disabling either sync plugin or forgetting its key keeps downloaded maps.

## Additional plugins

Install or update optional plugins under **Plugins > Additional**. These run as
trusted code in the game window and can contact other services. Read
[Data and privacy](data-and-privacy.md#network-access) before using them.
For writing a plugin, see the [plugin guide](../plugins/README.md).
