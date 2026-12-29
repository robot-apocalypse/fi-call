# Fi Call

A tiny Mac app that opens phone number (`tel:`) links in [Google Fi web calling](https://messages.google.com/fiwebcalls) instead of Apple's Phone app.

Click a phone number link in any app, and Chrome or Firefox opens Google Fi with a "Call +1 555-555-0123?" box. Click **Call** to dial, or **Cancel**.

> **Unofficial.** This project is not affiliated with, endorsed by, or supported by Google. Google Fi is a trademark of Google LLC.

## Requirements

- macOS 26 or later. It has only been tested on macOS 27.2.1. `set-default.sh phone` expects Apple's Phone app.
- Google Chrome or Firefox, signed in to the Google Account for your Fi plan
- A Google Fi plan that supports [web calls](https://fi.google.com/about/web-calls-and-messages), which currently means your main phone is an Android phone

## Install

Put this folder where you want to keep it, since the app runs from here. Then, in Terminal, from this folder:

```bash
./build.sh
```

```bash
./set-default.sh fi
```

The first command builds `Fi Call.app`, which opens links in Chrome. To use Firefox, run `./build.sh firefox` instead. You can rebuild at any time to change browsers.

The second command makes it the default app for `tel:` links and prints the previous default, so you know what to go back to.

You can also choose it in the Phone app, under **Settings > General > Default for calls**.

The first time you click a phone link on a web page, your browser may ask for permission to open Fi Call.

## Switch back or uninstall

```bash
./set-default.sh phone
```

This makes Apple's Phone app the default again. To use a different app, choose it in the Phone app's settings. To uninstall, switch back first, then delete this folder.

Run `./set-default.sh` with no arguments to see the current default.

## How it works

1. macOS passes the clicked link to Fi Call.
2. Fi Call checks that the link contains a phone number: 3 to 15 digits, with an optional leading `+` and common punctuation. Anything else shows an alert and does nothing.
3. It adds `+1` to 10-digit numbers, and `+` to 11-digit numbers that start with 1.
4. It copies the number to the clipboard as a backup, replacing what was there.
5. It opens Fi in your chosen browser with the number encoded in the part of the URL after `#`.

If the link includes an extension or extra digits, an alert shows them first so you can enter them after the call connects.

## Safety and privacy

- Fi Call never places a call. Fi dials only after you click **Call**.
- It doesn't store or log numbers, and makes no network requests of its own. The number does go to the Google Fi page in your browser, and the clipboard is readable by other apps.
- The link is validated, and the number is encoded and quoted before it reaches the shell command that opens the browser.

## Limitations

- **It may stop working without notice.** The URL format is undocumented and was found by reading the Fi page's code. If the call box stops appearing, paste the number from the clipboard instead.
- Numbers without a country code are treated as US numbers if they have 10 digits. Other lengths are passed on unchanged.
- Codes containing `*` or `#`, such as `*67`, are rejected.
- Each link opens a new browser tab. If Fi is open in more than one tab, it may ask where to make calls. Click **Use here**.

## Development

| File | Purpose |
| --- | --- |
| `FiCall.applescript` | The app's source |
| `build.sh` | Builds and locally signs `Fi Call.app` |
| `set-default.sh` | Shows or changes the default app for `tel:` links |
| `test.applescript` | Checks link parsing and the Fi URL |

After editing the source, rebuild and run the tests. They don't open anything or place calls.

```bash
./build.sh
```

```bash
osascript test.applescript
```

## License

[MIT](LICENSE)
