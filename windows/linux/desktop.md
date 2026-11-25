# WSL from the Windows desktop

For WSL setup from a shell, see `git show linux:windows/linux/readme.md`.

## Enable WSL in Windows Settings

1. **Windows Settings** > **System > Optional features** `ms-settings:optionalfeatures`
2. Click **More Windows features** `optionalfeatures`
3. Check **Virtual Machine Platform** and **Windows Subsystem for Linux**
4. Click OK and reboot

![Enable Windows Optional features](./.screenshots/optional-features.png)

## Open a terminal

Welcome to the [Terminal](https://www.youtube.com/watch?v=8gw0rXPMMPE);

![open-the-terminal](./.screenshots/open-terminal.png)

## Open WSL files in Explorer

```bash
# Linux roots are mounted back into Windows
explorer.exe '\\wsl.localhost\'
explorer.exe $(wslpath -w $HOME)

# Windows apps run with Linux files!
explorer.exe .
```

For development, keep project files in the Linux filesystem.

![Move programming files from Windows into WSL Linux](./.screenshots/warning.png)
