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

## WSL on Windows

The same shell setup runs in Ubuntu on WSL, with the apps on the Windows side.

* On Windows, install the apps with winget: `winget install Microsoft.PowerToys Git.Git Microsoft.VisualStudioCode GitHub.cli AgileBits.1Password AgileBits.1Password.CLI DEVCOM.JetBrainsMonoNerdFont Docker.DockerDesktop`, then `wsl --install -d Ubuntu` and restart.
* In Ubuntu, clone this repo to `~/personal/dotfiles` and run `~/personal/dotfiles/install-wsl.sh`. It installs the Brewfile through Homebrew on Linux, without the casks and App Store apps; links the dotfiles; installs Node and Python; and makes zsh the login shell.
* In 1Password on Windows: Settings → Developer → Use the SSH agent, and Integrate with WSL.
* Set Windows Terminal's font to JetBrainsMono NFM and its default profile to Ubuntu.

On WSL, `zshrc` points `ssh`, `ssh-add` and Git at Windows' own OpenSSH, which talks to 1Password's agent; Git for Windows' copies come first in `PATH` and can't. It also overrides `gitconfig`'s macOS paths through Git's environment config: commits are signed by `op-ssh-sign-wsl.exe` through `wsl/git-ssh-sign`, which leaves verifying to the local `ssh-keygen`, as the Windows signer can't read Linux paths such as `allowed_signers`; credentials go to Git Credential Manager from Git for Windows.

## Smaller Macs (optional)

On an older or smaller Mac, `./macos-lean.sh` turns off Siri and most window, Dock, Mission Control, Finder and Quick Look animations. It isn't part of `install.sh`. It also lists the settings macOS keeps out of a script's reach, which matter most: Reduce transparency (Accessibility → Display) and Reduce motion (Accessibility → Motion), which take out Liquid Glass's blur, and iTerm2's transparency and blur. On Razorback (8 GB M1, macOS 27) these took WindowServer from about 42% CPU to 4%.
