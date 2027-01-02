If you have 0.12.0 or older, please update: [0.13.0](https://github.com/s-kris/transfuse/releases/tag/v0.13.0) fixed a security problem with imported collections and pasted curl commands.

Which file to download:

- **Mac:** `transfuse-mac-arm64.dmg`. Apple silicon, macOS 15 or later. Open it and drag Transfuse to Applications. The `.zip` has the same app.
- **Mac with Intel (beta):** `transfuse-mac-x86_64.dmg`. macOS 15 or later.
- **Windows (beta):** `transfuse-windows-x86_64-setup.exe`, or the `.zip` with only the app. Windows 10 or 11, x64. The `.msi` installs it for everyone on a computer and needs an administrator. They aren't signed. If Windows stops it, choose More info, then Run anyway.
- **Ubuntu 24.04, Debian 13 or newer (beta):** `transfuse-linux-x86_64.deb`, x64. Run `sudo apt install ./transfuse-linux-x86_64.deb`.
- **Fedora (beta):** `transfuse-linux-x86_64.rpm`, x64. Run `sudo dnf install ./transfuse-linux-x86_64.rpm`.
- **Flatpak (beta):** `transfuse-linux-x86_64.flatpak`, x64. Run `flatpak install ./transfuse-linux-x86_64.flatpak`. The first time, this also downloads the Freedesktop runtime.
- **Snap (beta):** `transfuse-linux-x86_64.snap`, x64. Run `sudo snap install --dangerous ./transfuse-linux-x86_64.snap`. The option is needed because the file doesn't come from the Snap Store.
- **Other Linux (beta):** `transfuse-linux-x86_64.AppImage` or `transfuse-linux-x86_64.tar.gz`, x64, with glibc 2.38 or newer. Needs curl, a Vulkan driver, FreeType, HarfBuzz and Fontconfig. Import, Save and choosing files also need zenity, and encrypted WebSockets and gRPC need OpenSSL.

To update, click Update at the bottom of the list in the app. If that button says Get, download the new version here, and replace the old app or run the new installer. Your saved requests stay. Windows, Linux and Intel Macs have only been tested on GitHub's machines. Free and open source under the MIT License.
