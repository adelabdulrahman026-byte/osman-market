# شاشة الأسعار — برنامج الويندوز

The Windows program on a shop machine: it opens the price screen fullscreen,
starts with Windows, and keeps the last price it saw on the disk so a scan with
the network down still shows a name, a photo and a price.

## What it is

A wrapper around the live page at <https://osman-scan.surge.sh>. The page
itself is not edited and not rebuilt. `page/index.html` is that page, byte for
byte, and the program serves it from `127.0.0.1`:

- `page/index.html` is the page as it was on 2026-12-24,
  md5 `d217bba446392bb2f7eb7900db8c5726`. If the page is ever redeployed,
  fetch it again with `./fetch_page.sh` and the md5 in that file will change
  with it, so drift is visible instead of silent.
- The only change to what the browser receives is the database address
  (`https://jswandwvasileehciyyt.supabase.co`), rewritten to this program, plus
  one `<link rel="icon">` line so the window and taskbar show the shop's logo.
- Every read the page makes goes through this program. A successful answer is
  written to `%LOCALAPPDATA%\OsmanScan\cache`, and if the network does not
  answer, the kept answer for that exact question is served instead
  (`X-Osman-Cache: hit`). Photos go the same way, so an offline scan shows the
  photo too.
- A code that was never scanned before, with the network down, still says the
  page's own sentence: «مش قادر أوصل للسيرفر — جرّب تاني».

## What it does on Windows

- First run: writes `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` so it
  starts with Windows (no administrator needed), and puts
  «عثمان ماركت — شاشة الأسعار» on the desktop with the program's icon.
- Opens the page in kiosk mode, which is the mode that truly fills the screen:
  no title bar, no toolbar, no address bar. A second copy started by hand finds
  the first and just brings the screen up.
- The program's icon, version info and the desktop shortcut's icon are the
  shop's transparent logo (`page/logo.png`, from `assets/othman_logo.png`).

## Getting out of the screen

Two ways, both deliberate:

- **The small × in the bottom-left corner.** It is drawn by the program, not
  the page, and it closes the window and the program together.
- **Alt+F4**, which is what any Windows window answers to.

Either one ends the program; it does not reopen by itself, and it comes back
at the next Windows login. If the window falls over on its own instead — a
browser crash, a killed process — the program opens it again.

## The launch chain

Printed by `OsmanScan.exe --print-launch`, in this order, first one that stays
up wins:

1. Edge, `--kiosk <url> --no-first-run --no-default-browser-check`
2. Edge, `--app=<url> --start-fullscreen --no-first-run`
3. Chrome, kiosk, same flags as 1
4. Chrome, app mode, same flags as 2
5. `rundll32 url.dll,FileProtocolHandler <url>` — whatever Windows opens a
   link with, not fullscreen

A browser that exits within two seconds without showing a window (because it
handed the page to an instance that was already running) is treated as "did not
open" and the next step is tried.

## Build

```
./fetch_page.sh                       # only if the live page changed
go install github.com/josephspurrier/goversioninfo/cmd/goversioninfo@latest
$(go env GOPATH)/bin/goversioninfo -icon=icon.ico -o=rsrc.syso -64 -manifest=manifest.xml versioninfo.json
GOOS=windows GOARCH=amd64 CGO_ENABLED=0 go build -trimpath \
  -ldflags "-H=windowsgui -s -w" -o OsmanScan.exe .
```

`-H=windowsgui` is what keeps a console window from opening behind the screen.

## Checks that can be run without Windows

`--nobrowser --noinstall` serves the page and the database proxy without
opening a window, and `OSMAN_UPSTREAM` / `OSMAN_CACHE_DIR` point it at a test
server and a test folder. That is how the proxy, the rewrite, the cache and the
offline fallback are exercised on Linux with the same source that builds the
`.exe`.
