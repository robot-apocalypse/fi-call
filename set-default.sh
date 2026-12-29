#!/bin/zsh
# Shows or sets the default app for tel: links.
#   ./set-default.sh            show the current default
#   ./set-default.sh fi         use Fi Call
#   ./set-default.sh phone      switch back to Apple's Phone app
set -euo pipefail
cd "${0:A:h}"
case "${1:-show}" in
  show)  target="" ;;
  fi)    target="$PWD/Fi Call.app" ;;
  phone) target="/System/Applications/Phone.app" ;;
  *) echo "usage: $0 [show|fi|phone]" >&2; exit 2 ;;
esac
if [[ -n "$target" && ! -d "$target" ]]; then echo "Not found: $target" >&2; exit 1; fi
osascript -l JavaScript - "$target" <<'JS'
ObjC.import('AppKit');
function run(argv) {
  const ws = $.NSWorkspace.sharedWorkspace, tel = $.NSURL.URLWithString('tel:+15555550123');
  const current = () => { const d = ws.URLForApplicationToOpenURL(tel); return d.isNil() ? 'none' : d.path.js; };
  if (!argv[0]) return 'Default for tel: ' + current();
  const before = current();
  ws.setDefaultApplicationAtURLToOpenURLsWithSchemeCompletionHandler($.NSURL.fileURLWithPath(argv[0]), 'tel', $());
  // macOS may ask for confirmation, so wait up to 60 seconds for the change.
  for (let i = 0; i < 120 && current() !== argv[0]; i++)
    $.NSRunLoop.currentRunLoop.runUntilDate($.NSDate.dateWithTimeIntervalSinceNow(0.5));
  const after = current();
  if (after !== argv[0]) throw new Error('Default unchanged: ' + after);
  return 'Before: ' + before + '\nNow: ' + after;
}
JS
