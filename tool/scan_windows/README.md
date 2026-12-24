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

## Which browser it opens, and how many times

Exactly one browser, chosen once, kiosk mode, and no second guess:

1. **Edge**, if `msedge.exe` is installed — `--kiosk <url> --no-first-run
   --no-default-browser-check`. Nothing else is tried after it.
2. **Chrome**, only if Edge is not installed at all, with the same flags.
3. **The machine's own browser** (`rundll32 url.dll,FileProtocolHandler`), only
   if neither is installed. Not fullscreen; there is nothing else left.

`OsmanScan.exe --print-launch` prints the one command this machine would run.

The program does not watch the browser process to decide whether a window
appeared. A browser that hands the page to an instance already running in the
background exits immediately while the window opens perfectly well, and an
earlier version read that exit as a failure and walked on to the next browser —
so the shop's machine got Edge, then Chrome, then the default handler for one
screen.

**One instance, one window.** A second launch — the shortcut pressed twice, or
the autostart entry running while the screen is already up — finds the first
copy on its port, says so in the log, and stops without opening anything.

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
