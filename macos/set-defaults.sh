#!/usr/bin/env bash
# macOS preferences, grouped by area (mathiasbynens/.macos style).
# Only settings actually changed on the old Mac are here. Add to the matching section as you change more.
# Find a setting's key: `defaults read > before`, change it in System Settings, `defaults read > after`, diff.
set -euo pipefail

# Close System Settings so it doesn't overwrite these
osascript -e 'tell application "System Settings" to quit' 2>/dev/null || true

###############################################################################
# General UI                                                                  #
###############################################################################
defaults write -g AppleInterfaceStyle -string Dark

###############################################################################
# Dock                                                                        #
###############################################################################
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock tilesize -int 128

###############################################################################
# Finder                                                                      #
###############################################################################
# Column view by default
defaults write com.apple.finder FXPreferredViewStyle -string clmv

###############################################################################
# Restart affected apps                                                       #
###############################################################################
for app in Dock Finder; do killall "$app" >/dev/null 2>&1 || true; done
echo " ✓ macOS defaults applied (some need a logout)"
