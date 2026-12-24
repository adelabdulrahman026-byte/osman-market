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
- Opens the page in the program's **own window**, rendered by WebView2 inside
  this process: no browser behind it, no title bar, no address bar, and
  nothing to click away. The window is made borderless and stretched over the
  whole screen at start.
- If the machine has no WebView2 runtime, the program falls back to a browser
  in kiosk mode instead of showing nothing.
- The program's icon, version info and the desktop shortcut's icon are the
  shop's transparent logo (`page/logo.png`, from `assets/othman_logo.png`).

## The clock

The page shows a 24-hour clock. The program serves it as a 12-hour clock with
Arabic ص and م by **rewriting the page's own clock line in the bytes it
serves**, so the page itself renders twelve hours. Nothing runs afterwards and
nothing can block it; seconds and the date line are the page's own, untouched.
If the page ever changes so the line is not found, the program logs that it was
not rewritten rather than serving a clock it thinks is right.

## Which build is on the screen

`buildNumber` in `main.go` is drawn as a small quiet «نسخة N» in the bottom
right corner, and is also in `GET /state` and in the log line. A photograph of
the screen therefore says which build is running, and a second copy of a
**different** build takes over from a running one instead of deferring to it —
an older copy left running was how an old screen kept appearing after a new
build had been installed.

## The mouse pointer

The page hides the pointer (`cursor:none` on `body`) because it was written as a
display, not as something you click. The program rewrites that rule to
`cursor:default` in the bytes it serves, so the pointer behaves like an ordinary
Windows pointer everywhere: an arrow over the page, a text caret in the barcode
box, a hand over the ×. Nothing in the program touches the cursor itself — no
`SetCursor`, no `ShowCursor`, and none in the WebView2 library either.

## Getting out of the screen

Two ways, both deliberate:

- **The × in the bottom-left corner.** A white circle with a dark ×, 46 px
  drawn inside a 62 px button: what he sees is the circle, what he clicks is the
  larger button, so a near miss still closes the screen. It closes the window
  and the program together, and sits clear of the clock, the logo, the price and
  the barcode box.
- **Alt+F4**, which is what any Windows window answers to.

Either one ends the program; it does not reopen by itself, and it comes back
at the next Windows login. If the window falls over on its own instead — a
browser crash, a killed process — the program opens it again.

## The window

The page is hosted by **WebView2**, inside this process. That is why the screen
needs no browser: WebView2 is the rendering engine that ships with Windows
alongside Edge, and the program drives it directly through its COM interfaces.

- **The runtime.** WebView2 Evergreen is present on Windows 11 and on Windows 10
  machines that have Edge. `webviewloader` carries `WebView2Loader.dll` inside
  the .exe and unpacks it at run time, so there is nothing to place beside the
  program.
- **Fullscreen.** Not left to how the window was created. The handle the host
  returns is taken and its style is cleared of `WS_CAPTION`, `WS_THICKFRAME`,
  `WS_MINIMIZEBOX` and `WS_MAXIMIZEBOX` (`SetWindowLongPtrW`, `GWL_STYLE`), then
  the window is sized to the **full rectangle of its own monitor** — not the
  work area, so the taskbar is covered — with `SetWindowPos(HWND_TOP, …,
  SWP_FRAMECHANGED)`. It is not made topmost: a topmost window sits over
  anything that has to come up in front of it.
- **A changed screen.** Every two seconds the program compares the monitor
  rectangle it is on and refits when it moves, so a different resolution, a
  second monitor or a closed laptop lid does not leave the screen half sized.
  The library owns the window procedure, so this is a comparison rather than a
  `WM_DISPLAYCHANGE` hook — same effect, no subclassing of someone else's
  window.
- **No runtime on the machine.** `NewWithOptions` returns nil, the program says
  so in Arabic in a message box and in the log, and falls back to a browser in
  kiosk mode — Edge first, Chrome only if Edge is absent, the machine's own
  browser last. `--print-launch` prints both paths.
- **The browser fallback is kiosk every time.** It launches with a profile of
  its own (`%LOCALAPPDATA%\OsmanScan\browser`). Without that, a browser already
  running on the machine takes the URL from the new launch and opens it as an
  ordinary window with tabs and an address bar — which is what the shop saw the
  first time the runtime was missing. A launch with its own profile has no
  instance to hand off to, so it opens its own window, in kiosk.
- **One instance, one window.** A second launch asks the first whether a screen
  is really on the wall, and answers differently for a live copy and for one
  that only holds the port (see below).

## Telling a live screen from a dead program

A browser that hands the page to an instance already running exits at once
while the window opens perfectly well, so a process is no evidence either way.
The page itself is: the program injects a heartbeat into the page it serves
(`POST /alive` every 20 s), and `GET /state` reports `window: true` while those
beats are recent.

- **Live copy** (window up): a second launch exits without opening anything.
- **Stale copy** (port held, no window — a screen closed while its program
  stayed alive): the second launch asks it to stop (`POST /stop`), waits for the
  port, and takes over.
- **A copy too old to answer `/state`**: the second launch puts a window up for
  it with a browser, which outlives the second copy, and exits.

## When the server cannot be reached

The program writes `OsmanScan.log` beside the `.exe` (or in
`%LOCALAPPDATA%\OsmanScan\` when that folder is not writable), and it says
what happened rather than leaving it to be inferred:

- on startup, one keyless request to the database: `upstream check: reachable,
  HTTP 401 without a key (expected)`, or `upstream check: cannot reach … — dns
  (…)`. That single line separates "this machine cannot reach Supabase" from
  everything else.
- on every failed read: the kind, the full URL, the status if there was one,
  the transport error text, and whether the `apikey` and `Authorization`
  headers arrived (present and how long, or missing — never the value).

`GET /diag` returns the same thing as JSON. The page's own failure sentence is
rewritten to ask the program first, so the screen says what is true when the
program knows it: a refused key, no DNS, a TLS handshake that did not verify, a
server that did not answer in time, or a server error. When the program does
not know, the page's own «مش قادر أوصل للسيرفر — جرّب تاني» stays.

## Build

```
./fetch_page.sh                       # only if the live page changed
go install github.com/josephspurrier/goversioninfo/cmd/goversioninfo@latest
$(go env GOPATH)/bin/goversioninfo -icon=icon.ico -o=rsrc.syso -64 -manifest=manifest.xml versioninfo.json
GOOS=windows GOARCH=amd64 CGO_ENABLED=0 go build -trimpath \
  -ldflags "-H=windowsgui -s -w" -o OsmanScan.exe .
```

`-H=windowsgui` is what keeps a console window from opening behind the screen.
The window layer lives in `window_windows.go`; `window_other.go` is the stub
that lets the server, the proxy and the cache be built and tested off Windows.

## Checks that can be run without Windows

`--nobrowser --noinstall` serves the page and the database proxy without
opening a window, and `OSMAN_UPSTREAM` / `OSMAN_CACHE_DIR` point it at a test
server and a test folder. That is how the proxy, the rewrite, the cache and the
offline fallback are exercised on Linux with the same source that builds the
`.exe`.
