# Troubleshooting

| Problem | What to check |
| --- | --- |
| Windows blocks the EXE | Windows releases are unsigned. Download from this repository's Releases page and compare `SHA256SUMS.txt` if needed. After verifying the source, SmartScreen's **More info > Run anyway** allows launch. |
| macOS blocks the app | The app is not notarized. Verify the download came from this repository; macOS may require you to allow it in Privacy & Security. |
| Blank window on Windows | Check that WebView2 is installed. The setup EXE includes Microsoft's bootstrapper; the standalone EXE does not. |
| Blank window in a source build | Use the Wails build commands in [Contributing](CONTRIBUTING.md#development). Direct Go builds need `frontend/dist/` built first. |
| Linux build will not launch | Check for GTK 4 and WebKitGTK 6. AppImage also needs working FUSE support. The release is tested on Ubuntu 24.04. |
| Update fails | Check the connection and restart to check again. Hover the update action for its error. Retry or download the release manually; do not bypass digest or signature failures. AppImage updates are manual. |
| Panorama is missing, blurry or black | Try another location and check the connection. Coverage can disappear; high-resolution tiles may take a moment to load. |
| Added map files do not appear | Import through Maps **+** or drag-and-drop. Copying files into the data folder does not update the library index. |
| Sync fails | Check the service key and map ID. Failed downloads leave the last good local map available. Do not include API keys in bug reports. |
| A phone cannot join Local Party | Put it on the host's network and check that the firewall allows local connections to OhneGuessr. Guest Wi-Fi may block connections between devices. |

When [reporting a bug](https://github.com/ohne-b/OhneGuessr/issues), include the app
version, operating system, install type and steps to reproduce it. Remove private
names, paths and API keys from screenshots and files.
