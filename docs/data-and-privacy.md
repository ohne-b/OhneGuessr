# Data and privacy

## Local files

Maps and integration settings are stored here:

| System | Folder |
| --- | --- |
| Windows | `%LOCALAPPDATA%\OhneGuessr\` |
| macOS | `~/Library/Application Support/OhneGuessr/` |
| Linux | `$XDG_DATA_HOME/ohneguessr/` if `XDG_DATA_HOME` is absolute; otherwise `~/.local/share/ohneguessr/` |

`maps/` holds the map files and `maps.json` index. `plugin-data/` holds Map Making
App and Learnable Meta settings, including their API keys. Downloadable plugins
live in `plugins/`; their enabled state and settings live in `plugins.json`.
Keep these settings files private.

UI preferences, controls and streaks use the embedded browser's storage. On
Windows that storage is in `webview/` inside the data folder. On macOS and Linux
it is managed by the system WebView and is not all contained in the map folder.

## Backups

**Export all maps** saves map JSON files and their folder structure to a ZIP.
It excludes keys, sync settings and other internal metadata. Extract the ZIP
before importing the JSON files again. Deleting a map or folder in the launcher
permanently removes its files; export first if you want to keep a copy.

Quit the app before copying its data folder. That copy includes API keys and
settings; do not post it with a bug report. On macOS/Linux, copying this folder
alone does not back up the WebView preferences. Updates and uninstalling the app
leave the map data folder in place.

## Network access

Discord sharing is on by default. When the Discord desktop client is running,
OhneGuessr shares the menu, solo movement mode or current Country Streak and
clears the activity during Local Party and Challenges. To turn sharing off,
clear **Share activity on Discord** under **Game**. Updates keep your saved choice.

Street View loads from Google. The guess map loads tiles from the selected map
provider. These services receive requests for the locations you view. Local map
files do not make the game playable offline.

Update checks and plugin downloads contact GitHub. Map Making App and Learnable
Meta sync contact those services using your keys; Learnable Meta also supplies
round clues. Their sync keys stay in the backend and are excluded from map exports.

Additional plugins run in the renderer with browser and DOM access. PlantNet
sends a captured image for identification; Translator sends an image to OCR.space
and recognised text to MyMemory. Nearby Explorer queries Wikipedia; Local Radio
queries Radio Browser and plays station streams. Coverage Info uses location
lookup and flag services. Enable only plugins whose behaviour you accept.

Local Party serves a join page on your network. People with the link can join
while the lobby is open; use it on a trusted network. Challenge files contain
round locations and guesses in readable JSON, so anyone with the file can see them.
