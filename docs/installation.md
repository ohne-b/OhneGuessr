# Installation and updates

Download a build from [Releases](https://github.com/ohne-b/OhneGuessr/releases).
Choose the file for your system; `VERSION` below is the release number.

| System | Download |
| --- | --- |
| Windows 10 or later, x64 | `OhneGuessr-VERSION-windows-x64-setup.exe` |
| macOS 12 or later, Intel or Apple silicon | `OhneGuessr-VERSION-macos.dmg` |
| Linux, x64 | `OhneGuessr-VERSION-linux-x64.deb` or `.AppImage` |

## Windows

Run the setup EXE, then open OhneGuessr from Start. Setup installs for your user
in `%LOCALAPPDATA%\Programs\OhneGuessr` by default. For a new installation, you can
choose another empty folder your account can write to. Setup and updates reuse
an existing installation's folder; maps and settings stay in AppData.
Setup runs Microsoft's WebView2 installer if the runtime is missing.

For use without installation, download `OhneGuessr-VERSION-windows-x64.exe`.
It still needs WebView2 and uses the same [data folder](data-and-privacy.md) as
the installed app; settings are not stored beside the EXE.

Windows builds are unsigned. See [Troubleshooting](troubleshooting.md) if Windows
blocks the download or launch.

## macOS

Open the DMG and drag OhneGuessr into Applications. The app supports both Intel
and Apple silicon. It is ad-hoc signed, without Apple notarization, so macOS may
block the first launch.

The `.app.tar.gz` file is for the updater. Use the DMG for a manual installation.

## Linux

For Debian/Ubuntu systems, install the `.deb` with your package manager or run
`sudo apt install ./OhneGuessr-VERSION-linux-x64.deb` from its download folder.
The package needs WebKitGTK 6 and `pkexec`; the release is tested on Ubuntu 24.04.

For AppImage, make the file executable and run it. GTK 4 and WebKitGTK 6 are still
required on the host; these libraries are not bundled. If mounting fails, check
that your distribution has FUSE support for AppImages.

## Updates

An available update appears at the bottom of the launcher. Select it to start
the updater. Windows and macOS support in-app updates. Linux supports them for
the `.deb` installation and asks for administrator authentication before APT
installs the package. Update AppImages manually from Releases.

The updater checks the download's SHA-256 digest and Ed25519 signature before
installation. `latest.json` and `SHA256SUMS.txt` are release metadata, not files
you need to install. Updates keep your maps and settings.

For source builds, see [Contributing](CONTRIBUTING.md#development).
