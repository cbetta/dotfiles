# Windows setup: apps, Mac-like shortcuts and settings, Git with 1Password, WSL.
# Run from this repo's clone in ~/personal/dotfiles on Windows; safe to re-run:
#   powershell -ExecutionPolicy Bypass -File $HOME\personal\dotfiles\windows\install.ps1
# Windows asks to approve admin prompts for some installers and for WSL.
# -DefenderExclusions also stops Defender's real-time scanning of ~\code, ~\personal and the WSL disks
# (faster Git, npm and builds, but files there aren't scanned for malware); it asks for admin.
param([switch]$DefenderExclusions)
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$utf8 = New-Object System.Text.UTF8Encoding($false)  # no BOM: PowerToys can't read JSON with one
function Write-Utf8([string]$Path, [string]$Text) { [IO.File]::WriteAllText($Path, $Text, $utf8) }
function Write-Step([string]$Text) { Write-Host "==> $Text" -ForegroundColor Cyan }
# New-Item -Force on an existing registry key recreates it, wiping its values and subkeys, so only create missing keys
function New-RegKey([string]$Path) { if (-not (Test-Path $Path)) { New-Item $Path -Force | Out-Null } }

Write-Step 'Apps (winget)'
$apps = 'Microsoft.PowerToys', 'Git.Git', 'Microsoft.PowerShell', 'GitHub.cli', 'AgileBits.1Password',
        'AgileBits.1Password.CLI', 'DEVCOM.JetBrainsMonoNerdFont', 'Docker.DockerDesktop'
$installed = winget list --source winget --accept-source-agreements --disable-interactivity | Out-String
foreach ($id in $apps) {
  if ($installed -match [regex]::Escape($id)) { Write-Host "$id already installed"; continue }
  winget install --id $id -e --source winget --accept-package-agreements --accept-source-agreements --disable-interactivity
}
# VS Code's user installer can hang on a hidden dialog under winget's default arguments
if ($installed -notmatch 'Microsoft\.VisualStudioCode') {
  winget install --id Microsoft.VisualStudioCode -e --source winget --scope user --accept-package-agreements `
    --accept-source-agreements --disable-interactivity `
    --override '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /MERGETASKS=!runcode,addcontextmenufiles,addcontextmenufolders,associatewithfiles,addtopath'
}

Write-Step 'Keyboard layout: United Kingdom (Apple), the only one'
# Boot Camp installs Apple's layouts but Windows starts on US (PC), which puts ` and \ and § on the wrong keys of a
# UK Mac keyboard. One layout only, so Alt+Shift (Option+Shift+arrows) never switches layouts.
$langs = Get-WinUserLanguageList
$langs[0].InputMethodTips.Clear(); $langs[0].InputMethodTips.Add('0409:A0000809')
Set-WinUserLanguageList $langs -Force -WarningAction SilentlyContinue
Set-WinDefaultInputMethodOverride -InputTip '0409:A0000809'

Write-Step 'Keyboard, Explorer, animations, Start and ads'
Add-Type -Namespace Dotfiles -Name SPI -MemberDefinition '[DllImport("user32.dll")] public static extern bool SystemParametersInfo(uint a, uint b, System.IntPtr c, uint d);'
[void][Dotfiles.SPI]::SystemParametersInfo(0x0017, 0, [IntPtr]::Zero, 3)   # key repeat delay: shortest
[void][Dotfiles.SPI]::SystemParametersInfo(0x000B, 31, [IntPtr]::Zero, 3)  # key repeat rate: fastest
[void][Dotfiles.SPI]::SystemParametersInfo(0x1043, 0, [IntPtr]::Zero, 3)   # no animations inside windows
Set-ItemProperty 'HKCU:\Control Panel\Desktop\WindowMetrics' MinAnimate '0'
$adv = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
Set-ItemProperty $adv HideFileExt 0 -Type DWord               # show file extensions
Set-ItemProperty $adv TaskbarAnimations 0 -Type DWord
Set-ItemProperty $adv Start_IrisRecommendations 0 -Type DWord # no tips and promotions in Start
Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' EnableTransparency 0 -Type DWord
New-RegKey 'HKCU:\Software\Policies\Microsoft\Windows\Explorer'
Set-ItemProperty 'HKCU:\Software\Policies\Microsoft\Windows\Explorer' DisableSearchBoxSuggestions 1 -Type DWord  # no web results in Start
$cdm = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
New-RegKey $cdm
foreach ($k in 'SilentInstalledAppsEnabled', 'SystemPaneSuggestionsEnabled', 'SoftLandingEnabled', 'RotatingLockScreenOverlayEnabled',
               'SubscribedContent-338387Enabled', 'SubscribedContent-338388Enabled', 'SubscribedContent-338389Enabled',
               'SubscribedContent-353694Enabled', 'SubscribedContent-353696Enabled', 'SubscribedContent-310093Enabled') {
  Set-ItemProperty $cdm $k 0 -Type DWord  # suggestions in Start, Settings and the lock screen; silent app installs
}

Write-Step 'Touchpad: right-click with two fingers only'
# Precision Touchpads (after the Boot Camp update) also right-click on the lower-right corner by default. Off, as
# on a Mac: two-finger click or tap right-clicks, any other click is a left click. May apply after signing out.
$ptp = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\PrecisionTouchPad'
New-RegKey $ptp
Set-ItemProperty $ptp RightClickZoneEnabled 0 -Type DWord
Set-ItemProperty $ptp TwoFingerTapEnabled 1 -Type DWord

Write-Step 'Remove bundled apps'
$remove = 'Microsoft.BingNews', 'Microsoft.BingWeather', 'Microsoft.BingSearch', 'Microsoft.MicrosoftSolitaireCollection',
          'Clipchamp.Clipchamp', 'Microsoft.SkypeApp', 'Microsoft.GamingApp', 'Microsoft.XboxApp', 'Microsoft.MixedReality.Portal',
          'Microsoft.Microsoft3DViewer', 'Microsoft.MSPaint', 'Microsoft.People', 'Microsoft.ZuneVideo', 'Microsoft.WindowsMaps',
          'Microsoft.windowscommunicationsapps', 'Microsoft.PowerAutomateDesktop', 'Microsoft.Office.OneNote', 'Microsoft.Getstarted'
foreach ($n in $remove) { Get-AppxPackage -Name $n | ForEach-Object { Remove-AppxPackage $_; Write-Host "removed $n" } }

Write-Step 'PowerToys: Cmd shortcuts, Command Palette, Peek'
# Under Boot Camp, Cmd is the left Windows key. powertoys-keyboard.json remaps left-Cmd shortcuts to their Ctrl
# versions (C, V, X, Z, A, S, T, W, F, R, N...), Cmd+Q to Alt+F4, Cmd+Tab to Alt+Tab, Cmd+Space to the Command
# Palette, Cmd+Shift+4 to a region screenshot, Cmd+arrows to Home/End, Option+arrows to word jumps, and the same
# with Shift to select; Cmd+M and Cmd+H minimise. In Windows Terminal only, Cmd+C/V/T/W/N/F use Terminal's
# Ctrl+Shift versions, so Ctrl+C still interrupts; Cmd+Backspace deletes to the line start and Cmd+K clears.
$pt = Join-Path $env:LOCALAPPDATA 'Microsoft\PowerToys'
$ptExe = Join-Path $env:LOCALAPPDATA 'PowerToys\PowerToys.exe'
if (-not (Test-Path "$pt\settings.json")) { Start-Process $ptExe; Start-Sleep 15 }  # first run writes its settings
Get-Process PowerToys* -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep 2
New-Item -ItemType Directory -Force "$pt\Keyboard Manager" | Out-Null
Write-Utf8 "$pt\Keyboard Manager\default.json" (Get-Content "$PSScriptRoot\powertoys-keyboard.json" -Raw)
$s = Get-Content "$pt\settings.json" -Raw | ConvertFrom-Json
$s.enabled.'Keyboard Manager' = $true
$s.enabled.'Shortcut Guide' = $false  # pops up whenever Cmd (Win) is held
$s.enabled.FindMyMouse = $false       # double-Ctrl trigger
$s.enabled.Peek = $true               # Space in Explorer, like Quick Look
$s.enabled.CmdPal = $true
$s.enabled.AltWindowCycle = $true     # Cmd+` switches between windows of the same app, set below
Write-Utf8 "$pt\settings.json" ($s | ConvertTo-Json -Depth 10)
# The ` key, next to left Shift on a UK Mac keyboard, is virtual key 220 under the United Kingdom (Apple) layout
New-Item -ItemType Directory -Force "$pt\AltWindowCycle" | Out-Null
Write-Utf8 "$pt\AltWindowCycle\settings.json" (@{ name = 'AltWindowCycle'; version = '1.0'; properties = @{
  next_window_shortcut     = @{ win = $true; ctrl = $false; alt = $false; shift = $false; code = 220; key = '' }
  previous_window_shortcut = @{ win = $true; ctrl = $false; alt = $false; shift = $true; code = 220; key = '' } } } | ConvertTo-Json -Depth 5)
Start-Process $ptExe

Write-Step 'Git: ~/.gitconfig includes ../gitconfig and windows/gitconfig'
$r = $repo -replace '\\', '/'
Write-Utf8 "$HOME\.gitconfig" "# Written by $r/windows/install.ps1`n[include]`n`tpath = $r/gitconfig`n`tpath = $r/windows/gitconfig`n"
New-Item -ItemType Directory -Force "$HOME\.config\git" | Out-Null
Copy-Item "$repo\config\git\*" "$HOME\.config\git\" -Force  # gr4vy, ignore, allowed_signers (no symlinks without admin)
New-Item -ItemType Directory -Force "$HOME\code", "$HOME\personal" | Out-Null

Write-Step 'Windows Terminal: Nerd Font, Ubuntu by default'
$wt = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
if (Test-Path $wt) {
  $j = Get-Content $wt -Raw | ConvertFrom-Json
  if (-not $j.profiles.defaults) { $j.profiles | Add-Member defaults ([pscustomobject]@{}) -Force }
  $j.profiles.defaults | Add-Member font ([pscustomobject]@{ face = 'JetBrainsMono NFM'; size = 12 }) -Force
  $j.profiles.defaults | Add-Member padding '8' -Force
  $j | Add-Member copyOnSelect $true -Force
  $ubuntu = $j.profiles.list | Where-Object { $_.source -eq 'Microsoft.WSL' -and $_.name -eq 'Ubuntu' }
  if ($ubuntu) { $j.defaultProfile = $ubuntu.guid; $ubuntu | Add-Member startingDirectory '~' -Force }
  Write-Utf8 $wt ($j | ConvertTo-Json -Depth 20)
} else { Write-Host 'Open Windows Terminal once, then re-run this script to set its font and default profile.' }

Write-Step 'Speed: startup apps, Edge, WSL memory, power mode'
# Docker Desktop (starts a VM) and Edge (Chrome is the browser) don't start at sign-in; 3 = disabled in Task Manager
$sa = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
New-RegKey $sa
$run = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -ErrorAction SilentlyContinue
if ($run) {
  $run.PSObject.Properties.Name | Where-Object { $_ -match '^(Docker Desktop|MicrosoftEdgeAutoLaunch_)' } | ForEach-Object {
    Set-ItemProperty $sa $_ ([byte[]](3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)) -Type Binary; Write-Host "no autostart: $_"
  }
}
$docker = "$env:APPDATA\Docker\settings-store.json"
if (Test-Path $docker) {
  $j = Get-Content $docker -Raw | ConvertFrom-Json; $j | Add-Member AutoStart $false -Force
  Write-Utf8 $docker ($j | ConvertTo-Json -Depth 20)
}
$edge = 'HKCU:\Software\Policies\Microsoft\Edge'
New-RegKey $edge
Set-ItemProperty $edge StartupBoostEnabled 0 -Type DWord    # no preloading at sign-in
Set-ItemProperty $edge BackgroundModeEnabled 0 -Type DWord  # nothing left running after closing it
# WSL (Ubuntu and Docker) capped at 4 GB, handing unused memory back; applies after `wsl --shutdown`
Copy-Item "$PSScriptRoot\wslconfig" "$HOME\.wslconfig" -Force
# Best performance power mode when plugged in. Windows only sets the mode for the current power source,
# through the API the Settings app uses (the registry key is locked even for admins); battery stays Balanced.
Add-Type -Namespace Dotfiles -Name Power -MemberDefinition '[DllImport("powrprof.dll")] public static extern uint PowerSetActiveOverlayScheme(System.Guid g);'
$onAC = (Get-CimInstance -Namespace root/wmi BatteryStatus -ErrorAction SilentlyContinue | Select-Object -First 1).PowerOnline
if ($onAC -ne $false) { [void][Dotfiles.Power]::PowerSetActiveOverlayScheme([Guid]'ded574b5-45a0-4f42-8737-46345c09c238'); Write-Host 'Best performance on AC' }
else { Write-Host 'On battery: plug in and re-run to set Best performance for AC' }

if ($DefenderExclusions) {
  Write-Step 'Defender: skip ~\code, ~\personal and the WSL disks (admin)'
  $paths = @("$HOME\code", "$HOME\personal") + @(Get-ChildItem "$env:LOCALAPPDATA\wsl", "$env:LOCALAPPDATA\Docker\wsl" -Recurse -Filter *.vhdx -ErrorAction SilentlyContinue | ForEach-Object FullName)
  $cmd = 'Add-MpPreference -ExclusionPath ' + (($paths | ForEach-Object { "'$_'" }) -join ',')
  $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($cmd))
  Start-Process powershell.exe -ArgumentList '-NoProfile', '-EncodedCommand', $encoded -Verb RunAs -Wait -WindowStyle Hidden
  $paths | ForEach-Object { Write-Host "excluded $_" }
}

Write-Step 'WSL with Ubuntu'
$env:WSL_UTF8 = 1
if ((wsl -l -q 2>$null) -notcontains 'Ubuntu') {
  Start-Process wsl.exe -ArgumentList '--install', '-d', 'Ubuntu', '--no-launch' -Verb RunAs -Wait
  Write-Host 'Restart Windows, then re-run this script to finish installing Ubuntu.'
} else {
  wsl --set-default Ubuntu
}

Write-Host @'

Done. By hand (see README):
  - 1Password: Settings > Developer > Use the SSH agent, Integrate with WSL, Remember key approval until 1Password locks;
    Settings > Security > Unlock using Windows Hello
  - Apple Software Update: install the latest Boot Camp update (6.1.15+ makes the trackpad a Precision Touchpad)
  - Boot Camp Control Panel: tap to click, two-finger right-click (only needed before that update)
  - Sign out and back in for the animation settings
  - Ubuntu: open it once to create your user, then clone this repo to ~/personal/dotfiles and run install-wsl.sh
'@
