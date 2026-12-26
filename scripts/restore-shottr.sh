#!/usr/bin/env bash
set -euo pipefail

preferences_dir="$HOME/Library/Containers/cc.ffitch.shottr/Data/Library/Preferences"
if [[ ! -d "$preferences_dir" ]]; then
  echo "Open and quit Shottr before restoring its settings." >&2
  exit 1
fi

domain="$preferences_dir/cc.ffitch.shottr"

/usr/bin/defaults write "$domain" afterGrabCopy -bool true
/usr/bin/defaults write "$domain" afterGrabSave -bool false
/usr/bin/defaults write "$domain" afterGrabShow -bool true
/usr/bin/defaults write "$domain" alwaysOnTop -bool true
/usr/bin/defaults write "$domain" captureCursor -string auto
/usr/bin/defaults write "$domain" colorFormat -string HEX
/usr/bin/defaults write "$domain" copyOnEsc -bool true
/usr/bin/defaults write "$domain" downscaleOnSave -bool false
/usr/bin/defaults write "$domain" enableMagicMouseZoom -bool false
/usr/bin/defaults write "$domain" expandableCanvas -bool true
/usr/bin/defaults write "$domain" ocrRemoveBreaks -bool false
/usr/bin/defaults write "$domain" primaryOCRLang -string en-US
/usr/bin/defaults write "$domain" realPixels -bool false
/usr/bin/defaults write "$domain" saveFormat -string Auto
/usr/bin/defaults write "$domain" saveOnEsc -bool false
/usr/bin/defaults write "$domain" showDockIcon -int 1
/usr/bin/defaults write "$domain" showMenubarIcon -int 1
/usr/bin/defaults write "$domain" snappingMode -int 2
/usr/bin/defaults write "$domain" windowShadow -string transparent
/usr/bin/defaults write "$domain" windowSolidColor -string '#404448'
/usr/bin/defaults write "$domain" KeyboardShortcuts_anyWindow -string '{"carbonModifiers":768,"carbonKeyCode":21}'
/usr/bin/defaults write "$domain" KeyboardShortcuts_area -string '{"carbonKeyCode":20,"carbonModifiers":768}'
/usr/bin/defaults write "$domain" KeyboardShortcuts_fullscreen -bool false
/usr/bin/defaults write "$domain" KeyboardShortcuts_ocr -string '{"carbonModifiers":6400,"carbonKeyCode":31}'
/usr/bin/defaults write "$domain" KeyboardShortcuts_reopen -string '{"carbonKeyCode":19,"carbonModifiers":768}'
/usr/bin/defaults write "$domain" KeyboardShortcuts_window -bool false
