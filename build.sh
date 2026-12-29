#!/bin/zsh
# Builds "Fi Call.app" next to this script. Does not change any default app.
#   ./build.sh            open links in Google Chrome
#   ./build.sh firefox    open links in Firefox
set -euo pipefail
browser="${1:-chrome}"
case "$browser" in chrome|firefox) ;; *) echo "usage: $0 [chrome|firefox]" >&2; exit 2 ;; esac
cd "${0:A:h}"
app="Fi Call.app"
rm -rf "$app"
osacompile -o "$app" FiCall.applescript
p="$app/Contents/Info.plist"
plutil -replace CFBundleIdentifier -string local.fi-call "$p"
plutil -replace CFBundleName -string "Fi Call" "$p"
plutil -replace FiCallBrowser -string "$browser" "$p"
plutil -replace LSUIElement -bool true "$p"
plutil -replace CFBundleURLTypes -json '[{"CFBundleURLName":"Phone number","CFBundleTypeRole":"Viewer","CFBundleURLSchemes":["tel"]}]' "$p"
# Editing Info.plist invalidates the signature, so sign again (ad hoc, local only).
codesign --force --sign - "$app"
codesign --verify --strict "$app"
echo "Built $PWD/$app (opens $browser)"
