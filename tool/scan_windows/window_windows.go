//go:build windows

package main

import (
	"fmt"
	"log"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"time"
	"unsafe"

	webview2 "github.com/jchv/go-webview2"
	"golang.org/x/sys/windows"
)

// hasOwnWindow says the screen is the program's own window rather than a
// browser's.
const hasOwnWindow = true

// showScreen puts the price screen on the wall.
//
// The program's own window first: WebView2 renders the page inside this
// process, so there is no browser behind it, no address bar, no second
// window, and nothing that can be clicked away. The browser in kiosk mode is
// kept only for a machine that does not have the WebView2 runtime.
func showScreen(target string) {
	if w := ownWindow(target); w != nil {
		w.Run() // blocks for as long as the screen is up
		return
	}
	openWindow(target)
}

func ownWindow(target string) webview2.WebView {
	w := webview2.NewWithOptions(webview2.WebViewOptions{
		Debug:     false,
		AutoFocus: true,
		DataPath:  webviewDataPath(),
		WindowOptions: webview2.WindowOptions{
			Title:  "عثمان ماركت — شاشة الأسعار",
			Width:  1280,
			Height: 800,
			IconId: 1,
		},
	})
	if w == nil {
		noRuntimeNotice()
		return nil
	}
	hwnd := uintptr(w.Window())
	fullscreen(hwnd)
	go watchScreen(hwnd)
	w.Navigate(target)
	noteOwnWindow(true)
	stopScreen = func() {
		noteOwnWindow(false)
		w.Dispatch(func() { w.Destroy() })
	}
	return w
}

// noRuntimeNotice says, in Arabic and in the log, why a browser is about to
// appear. A browser on the screen looks like the program failing; it is not,
// and the person in front of it should be able to read why.
func noRuntimeNotice() {
	const body = "شاشة الأسعار بتشتغل جوه البرنامج نفسه لما يكون WebView2 متسطب على الجهاز.\n\n" +
		"مش لاقيه هنا، فهفتح الشاشة في المتصفح بدل منه — نفس الشاشة، بس بمتصفح.\n\n" +
		"سطّب Microsoft Edge WebView2 Runtime، وبعدها شغّل البرنامج تاني، وهيفتح لوحده من غير متصفح."
	const title = "عثمان ماركت — شاشة الأسعار"
	log.Printf("WebView2 runtime is not installed — the screen will open in a browser instead")
	log.Printf("سطّب Microsoft Edge WebView2 Runtime وبعدها شغّل البرنامج تاني")
	t, errT := windows.UTF16PtrFromString(body)
	c, errC := windows.UTF16PtrFromString(title)
	if errT != nil || errC != nil {
		return
	}
	procMessageBoxW.Call(0, uintptr(unsafe.Pointer(t)), uintptr(unsafe.Pointer(c)),
		mbOK|mbIconInformation|mbSetForeground)
}

// fullscreen gives the window no frame at all and covers the whole screen.
//
// It does not trust how the window was created: it takes the handle the
// WebView2 host returns, clears the caption, the thick frame and the minimize
// and maximize boxes from its style, then sizes it to the full rectangle of
// the monitor it is on — the monitor's rect, not its work area, so the taskbar
// is covered as well.
//
// The window is deliberately not made topmost: a topmost window sits over
// everything else on the machine, including anything that has to come up in
// front of it.
func fullscreen(hwnd uintptr) {
	style, _, _ := procGetWindowLongPtr.Call(hwnd, gwlStyle)
	_, _, _ = procSetWindowLongPtr.Call(hwnd, gwlStyle, frameStyle(style))

	monitor, _, _ := procMonitorFromWindow.Call(hwnd, monitorDefaultToNearest)
	var info monitorInfo
	info.cbSize = uint32(unsafe.Sizeof(info))
	if ok, _, _ := procGetMonitorInfoW.Call(monitor, uintptr(unsafe.Pointer(&info))); ok == 0 {
		return
	}
	x, y, width, height := screenBounds(screenRect{
		left:   info.rcMonitor.left,
		top:    info.rcMonitor.top,
		right:  info.rcMonitor.right,
		bottom: info.rcMonitor.bottom,
	})
	_, _, _ = procSetWindowPos.Call(hwnd, hwndTop, x, y, width, height, swpFrameChanged|swpShowWindow)
}

// watchScreen re-fits the window when the monitor it is on changes shape: a
// different resolution, a screen plugged in, a laptop lid closed. The library
// owns the window procedure, so instead of subclassing it the program compares
// the monitor rectangle a few times a minute and refits when it moves.
func watchScreen(hwnd uintptr) {
	last := currentMonitorRect(hwnd)
	for {
		time.Sleep(2 * time.Second)
		now, ok := monitorRect(hwnd)
		if !ok {
			return // the window is gone
		}
		if now != last {
			log.Printf("the screen changed — fitting the window to it again")
			fullscreen(hwnd)
			last = now
		}
	}
}

func currentMonitorRect(hwnd uintptr) screenRect {
	r, _ := monitorRect(hwnd)
	return r
}

func monitorRect(hwnd uintptr) (screenRect, bool) {
	monitor, _, _ := procMonitorFromWindow.Call(hwnd, monitorDefaultToNearest)
	if monitor == 0 {
		return screenRect{}, false
	}
	var info monitorInfo
	info.cbSize = uint32(unsafe.Sizeof(info))
	if ok, _, _ := procGetMonitorInfoW.Call(monitor, uintptr(unsafe.Pointer(&info))); ok == 0 {
		return screenRect{}, false
	}
	return screenRect{
		left:   info.rcMonitor.left,
		top:    info.rcMonitor.top,
		right:  info.rcMonitor.right,
		bottom: info.rcMonitor.bottom,
	}, true
}

// The Win32 pieces, named once.
var (
	user32                = windows.NewLazySystemDLL("user32.dll")
	procGetWindowLongPtr  = user32.NewProc("GetWindowLongPtrW")
	procSetWindowLongPtr  = user32.NewProc("SetWindowLongPtrW")
	procSetWindowPos      = user32.NewProc("SetWindowPos")
	procMonitorFromWindow = user32.NewProc("MonitorFromWindow")
	procGetMonitorInfoW   = user32.NewProc("GetMonitorInfoW")
	procMessageBoxW       = user32.NewProc("MessageBoxW")
)

type winRect struct{ left, top, right, bottom int32 }

type monitorInfo struct {
	cbSize    uint32
	rcMonitor winRect
	rcWork    winRect
	dwFlags   uint32
}

const (
	gwlStyle                = ^uintptr(15) // GWL_STYLE, -16
	monitorDefaultToNearest = 2
	swpFrameChanged         = 0x0020
	swpShowWindow           = 0x0040
	hwndTop                 = 0

	mbOK              = 0x00000000
	mbIconInformation = 0x00000040
	mbSetForeground   = 0x00010000
)

func webviewDataPath() string {
	base := os.Getenv("LOCALAPPDATA")
	if base == "" {
		base = os.TempDir()
	}
	dir := filepath.Join(base, appName, "webview")
	_ = os.MkdirAll(dir, 0o755)
	return dir
}

// openExternalWindow puts the screen up in a browser, which outlives this
// process, for the one case where another copy is serving the page.
func openExternalWindow(target string) { openWindow(target) }

func printScreen(target string) {
	fmt.Printf("window: this program's own WebView2 window, fullscreen, no browser — %s\n", target)
	if exe := pickBrowser(); exe != "" {
		fmt.Printf("if the WebView2 runtime is missing: %s %s\n", exe, strings.Join(kioskArgs(target), " "))
	} else {
		fmt.Printf("if the WebView2 runtime is missing: rundll32 url.dll,FileProtocolHandler %s\n", target)
	}
}

// pickBrowser is the one browser this program uses, chosen once and not
// reconsidered. Edge if it is installed, Chrome only when it is not.
//
// It deliberately does not watch the process to see whether a window appeared.
// A browser that hands the page to an instance already running in the
// background exits immediately while the window opens perfectly well, and
// reading that exit as "did not open" walked the old code from Edge to Chrome
// to the default handler on the shop's machine — three launches for one screen.
func pickBrowser() string {
	for _, group := range [][]string{edgeCandidates(), chromeCandidates()} {
		for _, exe := range group {
			if _, err := os.Stat(exe); err == nil {
				return exe
			}
		}
	}
	return ""
}

// kioskArgs is the browser fallback, and it is kiosk every time.
//
// The profile is the program's own, and that is the part that matters: a
// browser already running on the machine takes the URL from a new launch and
// opens it as an ordinary window with tabs and an address bar, which is
// exactly what the shop saw. A launch with its own profile has no instance to
// hand off to, so it opens its own window, in kiosk, with nothing around it.
func kioskArgs(target string) []string {
	args := []string{
		"--kiosk", target,
		"--no-first-run",
		"--no-default-browser-check",
		"--disable-features=Translate",
	}
	if dir := browserProfileDir(); dir != "" {
		args = append(args, "--user-data-dir="+dir)
	}
	return args
}

func browserProfileDir() string {
	base := os.Getenv("LOCALAPPDATA")
	if base == "" {
		return ""
	}
	dir := filepath.Join(base, appName, "browser")
	_ = os.MkdirAll(dir, 0o755)
	return dir
}

// openWindow starts exactly one browser, once.
func openWindow(target string) {
	exe := pickBrowser()
	if exe == "" {
		log.Printf("no Edge and no Chrome — opening the link with the machine's own browser")
		_ = exec.Command("rundll32", "url.dll,FileProtocolHandler", target).Start()
		return
	}
	cmd := exec.Command(exe, kioskArgs(target)...)
	if err := cmd.Start(); err != nil {
		log.Printf("%s did not start: %v", exe, err)
		return
	}
	setWindow(cmd)
	log.Printf("window: %s, kiosk", exe)
	supervise(exe, target, cmd)
}

// supervise keeps the screen up while the program runs. A clean exit is the
// shop closing the window — the corner button or Alt+F4 — and that is
// respected: the program stops with it. A window that falls over comes back.
func supervise(exe, target string, cmd *exec.Cmd) {
	for i := 0; i < 5; i++ {
		err := cmd.Wait()
		if err == nil || isClosing() {
			return
		}
		log.Printf("the window closed badly (%v), opening it again", err)
		time.Sleep(3 * time.Second)
		if isClosing() {
			return
		}
		next := exec.Command(exe, kioskArgs(target)...)
		if err := next.Start(); err != nil {
			return
		}
		setWindow(next)
		cmd = next
	}
}

func edgeCandidates() []string {
	return underBrowsers(`Microsoft\Edge\Application\msedge.exe`)
}

func chromeCandidates() []string {
	return underBrowsers(`Google\Chrome\Application\chrome.exe`)
}

// underBrowsers looks in both the machine-wide install folders and the
// per-user one, because Edge can be installed either way.
func underBrowsers(rel string) []string {
	var out []string
	for _, env := range []string{"ProgramFiles(x86)", "ProgramFiles", "LOCALAPPDATA"} {
		if dir := os.Getenv(env); dir != "" {
			out = append(out, filepath.Join(dir, rel))
		}
	}
	return out
}
