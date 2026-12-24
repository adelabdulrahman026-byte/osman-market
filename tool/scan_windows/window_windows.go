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
		log.Printf("no WebView2 runtime on this machine — falling back to a browser in kiosk mode")
		return nil
	}
	fullscreen(w.Window())
	w.Navigate(target)
	stopScreen = func() {
		w.Dispatch(func() { w.Destroy() })
	}
	return w
}

// fullscreen takes the title bar and the border off the window and covers the
// screen with it.
func fullscreen(handle unsafe.Pointer) {
	user32 := windows.NewLazySystemDLL("user32.dll")
	setWindowLong := user32.NewProc("SetWindowLongPtrW")
	setWindowPos := user32.NewProc("SetWindowPos")
	getSystemMetrics := user32.NewProc("GetSystemMetrics")

	width, _, _ := getSystemMetrics.Call(0)  // SM_CXSCREEN
	height, _, _ := getSystemMetrics.Call(1) // SM_CYSCREEN

	const (
		gwlStyle        = ^uintptr(15) // GWL_STYLE, -16
		wsPopup         = 0x80000000
		wsVisible       = 0x10000000
		swpFrameChanged = 0x0020
		swpShowWindow   = 0x0040
	)
	hwnd := uintptr(handle)
	_, _, _ = setWindowLong.Call(hwnd, gwlStyle, wsPopup|wsVisible)
	_, _, _ = setWindowPos.Call(hwnd, 0, 0, 0, width, height, swpFrameChanged|swpShowWindow)
}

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

func kioskArgs(target string) []string {
	return []string{"--kiosk", target, "--no-first-run", "--no-default-browser-check"}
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
