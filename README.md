# dotfiles

Re-usable dotfiles managed using `rcm`.

## Installation

* First, install [Homebrew](https://brew.sh)
* Then, clone this repo to `~/personal/dotfiles`, next to the apps, and run `~/personal/dotfiles/install.sh`

This installs everything in the `Brewfile` (CLI tools, Starship, zsh plugins, iTerm2, VS Code, Android Studio, OrbStack, 1Password, Rectangle, Tailscale, and Amphetamine from the App Store), Node LTS via nvm, and the latest Python via pyenv, and links the dotfiles into `~` with `rcup`.

The Starship prompt uses Nerd Font icons, so set iTerm2's font to JetBrainsMono Nerd Font Mono (Settings → Profiles → Text).

SSH keys come from 1Password, which also signs commits and tags (`gitconfig`). Turn on its SSH agent first: 1Password → Settings → Developer → Use the SSH agent. Then point `~/.ssh/config` at it with `IdentityAgent "~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"` under `Host *`.

`macos.sh` sets macOS preferences I want on every Mac (fast key repeat, so holding backspace clears text quickly, and tap to click); log out and back in for them to apply everywhere. `rectangle.sh` gives Rectangle the window shortcuts I used in SizeUp. Rectangle needs Accessibility access (System Settings → Privacy & Security → Accessibility) before they work.

Keep Spotlight out of the build and runtime caches, tens of thousands of files nobody searches: System Settings → Spotlight → Search Privacy… (at the bottom) → **+** → ⌘⇧G, then add `~/.gradle`, `~/.pyenv` and `~/.nvm`. macOS only allows this by hand, so `install.sh` ends with a reminder.

Git commits as `cbetta@gr4vy.com` in repos under `~/code` and as `cristiano@betta.io` everywhere else, such as `~/personal` (`gitconfig`, `config/git/gr4vy`). Both emails are in `allowed_signers`, as the same 1Password key signs for both.

Put anything only one Mac needs (work tools, PATH lines installers add) in `~/.zshrc.local`, which `zshrc` sources last. It isn't in the repo, as the repo is public.

## Windows (and WSL)

On Windows (set up on a Boot Camp MacBook), the apps and a Mac-like setup live on the Windows side, and the same shell setup runs in Ubuntu on WSL.

* On Windows, clone this repo to `~\personal\dotfiles` (`winget install Git.Git` first) and run `powershell -ExecutionPolicy Bypass -File $HOME\personal\dotfiles\windows\install.ps1`. Restart when it says so and run it again. It:
  * installs the apps with winget: PowerToys, Git, VS Code, PowerShell 7, the GitHub CLI, 1Password and its CLI, the Nerd Font and Docker Desktop;
  * sets the fastest key repeat, shows file extensions, and turns off animations, transparency, web results in Start, and ads and suggestions;
  * removes bundled apps (Xbox, News, Weather, Solitaire, Clipchamp, Skype…);
  * switches the keyboard layout to United Kingdom (Apple), the only one. Windows starts on US (PC), which puts \` on § and gives \\ on the \`~ key next to left Shift;
  * sets up PowerToys with Mac shortcuts on the left ⌘ key, which Boot Camp makes the Windows key (`windows/powertoys-keyboard.json`):
    * ⌘C/V/X/Z/A/S/T/W/F/R/N…, ⌘Q, ⌘Tab, ⌘Space for the Command Palette, and ⌘⇧4 for a screenshot;
    * ⌘←/→ for Home and End, ⌘↑/↓ for the top and bottom, and ⌥←/→ to jump words; add ⇧ to select;
    * ⌘M and ⌘H minimise, and ⌘\` cycles through an app's windows (PowerToys' window cycling);
    * in Windows Terminal, ⌘C/V/T/W/N/F use Terminal's Ctrl+⇧ versions, so Control+C still interrupts; ⌘⌫ deletes to the line start, and ⌘K clears;
    * Space in Explorer previews files, like Quick Look;
  * writes `~/.gitconfig` to include `gitconfig` and `windows/gitconfig`, which point SSH at Windows' own OpenSSH and signing at 1Password's `op-ssh-sign.exe`, and use Git Credential Manager;
  * sets Windows Terminal's font and makes Ubuntu its default profile;
  * speeds things up:
    * Docker Desktop and Edge no longer start at sign-in;
    * Edge no longer preloads or keeps running in the background (Edge then says it's "managed by your organization");
    * WSL is capped at 4 GB and hands unused memory back (`windows/wslconfig`);
    * the power mode is Best performance when plugged in. Run the script while plugged in, as Windows only sets the mode for the current power source;
  * installs WSL with Ubuntu.
* Optionally, add `-DefenderExclusions` to stop Defender's real-time scanning of `~\code`, `~\personal` and the WSL disks. Git, npm and builds get much faster, but files there aren't scanned for malware.
* In 1Password: Settings → Developer → Use the SSH agent, Integrate with WSL, and Remember key approval until 1Password locks; Settings → Security → Unlock using Windows Hello.
* On a T2 MacBook, install the latest Boot Camp update from Apple Software Update. From 6.1.15, the trackpad is a Windows Precision Touchpad, with natural scrolling, tap to click and three- and four-finger gestures in Settings → Touchpad. `install.ps1` turns off its lower-right-corner right-click, so only a two-finger click or tap right-clicks, as on a Mac. Before that update, set tap to click and two-finger right-click in the Boot Camp Control Panel.

Windows Search stays in Classic mode (libraries and Start only); Everything (`winget install voidtools.Everything`) is quicker for finding files. Turbo Boost is left on: capping the processor at 99% in the power plan would quiet the fan at the cost of slower bursts.
* In Ubuntu, clone this repo to `~/personal/dotfiles` and run `~/personal/dotfiles/install-wsl.sh`. It installs the Brewfile through Homebrew on Linux, without the casks and App Store apps; links the dotfiles; installs Node and Python; and makes zsh the login shell.

On WSL, `zshrc` points `ssh`, `ssh-add` and Git at Windows' own OpenSSH, which talks to 1Password's agent; Git for Windows' copies come first in `PATH` and can't. It also overrides `gitconfig`'s macOS paths through Git's environment config: commits are signed by `op-ssh-sign-wsl.exe` through `wsl/git-ssh-sign`, which leaves verifying to the local `ssh-keygen`, as the Windows signer can't read Linux paths such as `allowed_signers`; credentials go to Git Credential Manager from Git for Windows.

Windows can't sign in with a FIDO security key outside a work-managed (Entra ID) machine, and Touch ID doesn't work under Boot Camp, so Windows Hello means a PIN.

## Smaller Macs (optional)

On an older or smaller Mac, `./macos-lean.sh` turns off Siri and most window, Dock, Mission Control, Finder and Quick Look animations. It isn't part of `install.sh`. It also lists the settings macOS keeps out of a script's reach, which matter most: Reduce transparency (Accessibility → Display) and Reduce motion (Accessibility → Motion), which take out Liquid Glass's blur, and iTerm2's transparency and blur. On Razorback (8 GB M1, macOS 27) these took WindowServer from about 42% CPU to 4%.
