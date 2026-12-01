#!/usr/bin/env bash
# Saner defaults. "defaults write" sets hidden/visible macOS preferences.
# Safe to re-run.
set -uo pipefail

osascript -e 'tell application "System Settings" to quit' 2>/dev/null || true

### Finder
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder NewWindowTarget -string "PfHm"        # open home folder
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"   # list view
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.finder _FXSortFoldersFirst -bool true
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true  # no .DS_Store on network shares
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

### Keyboard
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false    # key repeat instead of accent popup
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false

### Caps Lock -> Control (same as System Settings > Keyboard > Modifier Keys)
# The setting is stored per keyboard, so this covers every keyboard connected now.
# Plug in an external keyboard first, or set it in System Settings later.
# 0x700000039 = Caps Lock, 0x7000000E0 = Left Control.
caps_to_ctrl='<dict><key>HIDKeyboardModifierMappingSrc</key><integer>30064771129</integer><key>HIDKeyboardModifierMappingDst</key><integer>30064771296</integer></dict>'
hidutil list --matching '{"PrimaryUsagePage":1,"PrimaryUsage":6}' 2>/dev/null \
  | awk '/^Devices:/{exit} $1 ~ /^0x/ {print $1, $2}' | sort -u \
  | while read -r vid pid; do
      defaults -currentHost write -g "com.apple.keyboard.modifiermapping.$((vid))-$((pid))-0" -array "$caps_to_ctrl"
    done
# Apply right away; the defaults above make it stick after logout/reboot.
hidutil property --set '{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0x700000039,"HIDKeyboardModifierMappingDst":0x7000000E0}]}' >/dev/null

### Input sources: Swedish - Pro + U.S., Cmd+Space toggles between them
layout() { printf '<dict><key>InputSourceKind</key><string>Keyboard Layout</string><key>KeyboardLayout ID</key><integer>%s</integer><key>KeyboardLayout Name</key><string>%s</string></dict>' "$1" "$2"; }
method() { printf '<dict><key>Bundle ID</key><string>%s</string><key>InputSourceKind</key><string>Non Keyboard Input Method</string></dict>' "$1"; }
defaults write com.apple.HIToolbox AppleEnabledInputSources -array \
  "$(layout 7 'Swedish - Pro')" \
  "$(layout 0 'U.S.')" \
  "$(method com.apple.CharacterPaletteIM)" \
  "$(method com.apple.PressAndHold)"
# Symbolic hotkey 60 = "Select the previous input source"; 64 = Spotlight (freed from Cmd+Space).
# Parameters: 32 = space char, 49 = space keycode, 1048576 = Cmd.
cmd_space='<dict><key>enabled</key><true/><key>value</key><dict><key>type</key><string>standard</string><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>1048576</integer></array></dict></dict>'
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 60 "$cmd_space"
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 64 '<dict><key>enabled</key><false/></dict>'
# 27 = "Move focus to next window" (current app's windows) on Option+Tab.
# 65535 = no char, 48 = Tab keycode, 524288 = Option.
opt_tab='<dict><key>enabled</key><true/><key>value</key><dict><key>type</key><string>standard</string><key>parameters</key><array><integer>65535</integer><integer>48</integer><integer>524288</integer></array></dict></dict>'
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 27 "$opt_tab"
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u 2>/dev/null || true

### Trackpad: tap to click + three-finger drag
for domain in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
  defaults write "$domain" Clicking -bool true
  defaults write "$domain" TrackpadThreeFingerDrag -bool true
done
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

### Screenshots -> ~/Screenshots
mkdir -p "$HOME/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Screenshots"
defaults write com.apple.screencapture disable-shadow -bool true

### Dock + windows
defaults write com.apple.dock orientation -string right
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0                 # show instantly on hover
defaults write com.apple.dock autohide-time-modifier -float 0         # no slide animation
defaults write com.apple.dock launchanim -bool false                  # no bouncing on app launch
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock tilesize -int 48
defaults write com.apple.dock mru-spaces -bool false                  # don't reorder Spaces
defaults write com.apple.WindowManager GloballyEnabled -bool false    # Stage Manager off

### Snappier animations
defaults write NSGlobalDomain NSAutomaticWindowAnimationsEnabled -bool false  # no zoom on new windows
defaults write NSGlobalDomain NSWindowResizeTime -float 0.001                 # instant sheets/dialogs
defaults write com.apple.dock expose-animation-duration -float 0.1            # quick Mission Control
defaults write com.apple.dock workspaces-swoosh-animation-off -bool true      # quick Space switching

### Misc
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true   # expanded save dialogs
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false   # save to disk, not iCloud
defaults write com.apple.TextEdit RichText -int 0                              # TextEdit plain text

for app in Finder Dock SystemUIServer; do killall "$app" >/dev/null 2>&1 || true; done
echo "Done. Some changes (keyboard, trackpad) need a logout/login."
echo "Raycast: set its hotkey to Option+Space during onboarding (Raycast doesn't expose it to scripts)."
