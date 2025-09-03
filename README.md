# VelociDrone-Linux
Run VelociDrone on Linux distributions that are not officially supported.

### Compatibility
Currently tested on: 
- OpenSUSE
- Arch
- Debian

It is likely to work on many others too.  
If you successfully run VelociDrone on another Linux distro, please [open an issue](https://github.com/jaimeetxebarria/VelociDrone-Linux/issues) so it can be added to the list.

### Installation
VelociDrone can be installed in two ways:
- **Local (recommended):** Installed only for your user account.
- **Global:** Creates a `velocidrone` group; only users in this group can run the application. Requires root privileges to install.

If you specify a custom directory, it will install as Local if the directory is inside `$HOME`, and as Global otherwise.

#### Steps:
1. Download the [Debian client](https://www.velocidrone.com/download/launcher?id=debian&export=download).
2. In the same directory as the downloaded ZIP, run:
   ```
   bash <(curl -sSL https://raw.githubusercontent.com/jaimeetxebarria/velocidrone-linux/main/install.sh)
   ```
3. You can now delete the ZIP.

Once installed, VelociDrone can be launched from your applications menu. The icon will appear blank until it is run the first time, since it has to be downloaded.

### Uninstallation
To uninstall VelociDrone, open a terminal anywhere and run:
```
bash <(curl -sSL https://raw.githubusercontent.com/jaimeetxebarria/velocidrone-linux/main/uninstall.sh)
```