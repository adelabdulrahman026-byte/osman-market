// Command osmanscan is the Windows price screen for Osman Market.
//
// It wraps the live page at https://osman-scan.surge.sh — the same HTML, byte
// for byte — and adds only what a program on a shop machine needs:
//
//   - it opens the page fullscreen, and starts itself with Windows;
//   - it serves the page from 127.0.0.1, so the screen never waits on a web
//     host;
//   - it stands in front of the shop's Supabase project: every read the page
//     makes goes through this program, and every answer is written to disk, so
//     a scan with the network down still shows the last known name, photo and
//     price instead of an error;
//   - it carries the shop's logo as the program's icon, the window's icon and
//     the desktop shortcut's icon.
//
// The page is not edited. The only change to what the browser receives is the
// address of the database, rewritten to this program, so that the cached
// answers are the ones the page reads.
package main

import (
	"bytes"
	_ "embed"
	"errors"
	"flag"
	"fmt"
	"io"
	"log"
	"net"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"sort"
	"strconv"
	"strings"
	"sync"
	"time"
)

const (
	appName = "OsmanScan"

	// The shop's own project. The page names the same address, and it is the
	// address this program replaces with itself before serving the page.
	defaultUpstream = "https://jswandwvasileehciyyt.supabase.co"

	firstPort       = 47821
	portTries       = 12
	upstreamTimeout = 8 * time.Second
	cacheBudget     = 400 << 20 // photos and answers kept on the disk
	maxBody         = 32 << 20
)

//go:embed page/index.html
var pageHTML []byte

//go:embed page/logo.png
var logoPNG []byte

type app struct {
	upstream string
	local    string
	cacheDir string
	client   *http.Client

	mu       sync.Mutex
	prunedAt time.Time
}

func main() {
	noBrowser := flag.Bool("nobrowser", false, "serve only, do not open a window")
	noInstall := flag.Bool("noinstall", false, "do not write the autostart entry or the desktop shortcut")
	printLaunch := flag.Bool("print-launch", false, "print the launch chain and exit")
	flag.Bool("boot", false, "started by Windows at login")
	flag.Parse()

	if *printLaunch {
		printLaunchChain("http://127.0.0.1:47821/")
		return
	}

	dir, err := cacheDir()
	if err != nil {
		log.Fatalf("no place to keep prices: %v", err)
	}

	a := &app{
		upstream: strings.TrimRight(envOr("OSMAN_UPSTREAM", defaultUpstream), "/"),
		cacheDir: dir,
		client:   &http.Client{Timeout: upstreamTimeout},
	}

	ln, port, err := listen()
	if err != nil {
		// A second copy: the screen is already up, so show it and stop.
		if ours := runningPort(); ours != 0 {
			openWindow(fmt.Sprintf("http://127.0.0.1:%d/", ours))
			return
		}
		log.Fatalf("cannot listen: %v", err)
	}
	a.local = fmt.Sprintf("http://127.0.0.1:%d", port)

	if runtime.GOOS == "windows" && !*noInstall {
		a.installOnce()
	}
	if !*noBrowser {
		go func() {
			time.Sleep(200 * time.Millisecond)
			openWindow(a.local + "/")
		}()
	}

	srv := &http.Server{Handler: a.routes(), ReadHeaderTimeout: 10 * time.Second}
	log.Printf("%s on %s — database %s — prices kept in %s", appName, a.local, a.upstream, a.cacheDir)
	if err := srv.Serve(ln); err != nil && !errors.Is(err, http.ErrServerClosed) {
		log.Fatal(err)
	}
}

// ── the screen ─────────────────────────────────────────────────────────────

// closeButton is the only thing added to the page besides the database address
// and the icon line. It is drawn by the program, so the page he approved keeps
// its design.
const closeButton = `<style>
#osman-close{position:fixed;left:10px;bottom:10px;width:34px;height:34px;padding:0;
border-radius:50%;border:1px solid rgba(15,42,80,.14);background:rgba(255,255,255,.55);
color:#0f2a50;font:400 20px/1 system-ui,-apple-system,Segoe UI,sans-serif;
display:flex;align-items:center;justify-content:center;cursor:pointer;
opacity:.5;transition:opacity .15s ease,background .15s ease;z-index:2147483647;
-webkit-tap-highlight-color:transparent}
#osman-close:hover,#osman-close:focus{opacity:.85;background:rgba(15,42,80,.10);outline:none}
</style><button id="osman-close" type="button" title="إغلاق" aria-label="إغلاق"
onclick="this.disabled=true;this.style.opacity='0.2';fetch('/close',{method:'POST'}).catch(function(){})">&#215;</button>`

func (a *app) routes() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("/healthz", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "text/plain; charset=utf-8")
		_, _ = io.WriteString(w, appName)
	})
	mux.HandleFunc("/favicon.png", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "image/png")
		w.Header().Set("Cache-Control", "public, max-age=86400")
		_, _ = w.Write(logoPNG)
	})
	mux.HandleFunc("/close", func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost {
			w.WriteHeader(http.StatusMethodNotAllowed)
			return
		}
		w.Header().Set("Content-Type", "text/plain; charset=utf-8")
		_, _ = io.WriteString(w, "closing")
		// Answer first, then go: the page shows the button dim while the
		// window and this program come down together.
		go func() {
			time.Sleep(120 * time.Millisecond)
			closeScreen()
		}()
	})
	mux.HandleFunc("/", a.serve)
	return mux
}

func (a *app) serve(w http.ResponseWriter, r *http.Request) {
	if r.URL.Path == "/" || r.URL.Path == "/index.html" {
		a.servePage(w)
		return
	}
	a.proxy(w, r)
}

func (a *app) servePage(w http.ResponseWriter) {
	body := bytes.ReplaceAll(pageHTML, []byte(defaultUpstream), []byte(a.local))
	// The logo on the window and in the taskbar is the shop's own, not the
	// browser's default page mark.
	link := []byte(`<link rel="icon" type="image/png" href="/favicon.png">`)
	if at := bytes.Index(body, []byte("<head>")); at >= 0 {
		cut := at + len("<head>")
		body = append(body[:cut], append(link, body[cut:]...)...)
	}
	// The way out of a kiosk window, without touching the page: a small, quiet
	// corner button that asks this program to close. It sits in the bottom-left
	// corner, which carries nothing the shop reads — the clock and the logo are
	// along the top, the barcode box bottom-right, the price on the right.
	if at := bytes.LastIndex(body, []byte("</body>")); at >= 0 {
		body = append(body[:at], append([]byte(closeButton), body[at:]...)...)
	}
	w.Header().Set("Content-Type", "text/html; charset=utf-8")
	w.Header().Set("Cache-Control", "no-store")
	_, _ = w.Write(body)
}

// ── the shop's database, with the last answer kept ─────────────────────────

func (a *app) proxy(w http.ResponseWriter, r *http.Request) {
	key := cacheKey(r.URL.RequestURI())
	req, err := http.NewRequest(r.Method, a.upstream+r.URL.RequestURI(), nil)
	if err != nil {
		http.Error(w, "bad request", http.StatusBadRequest)
		return
	}
	copyHeaders(req.Header, r.Header)
	// Let Go negotiate the encoding: a body we cache has to be plain text so
	// the addresses inside it can be pointed at this program.
	req.Header.Del("Accept-Encoding")
	req.Header.Del("Host")

	resp, err := a.client.Do(req)
	var body []byte
	if err == nil {
		defer resp.Body.Close()
		body, err = io.ReadAll(io.LimitReader(resp.Body, maxBody))
	}

	if err == nil && resp.StatusCode >= 200 && resp.StatusCode < 300 {
		ctype := resp.Header.Get("Content-Type")
		body = a.localize(body, ctype)
		if r.Method == http.MethodGet {
			a.writeCache(key, ctype, body)
		}
		w.Header().Set("Content-Type", ctype)
		w.Header().Set("X-Osman-Cache", "live")
		w.WriteHeader(resp.StatusCode)
		_, _ = w.Write(body)
		return
	}

	// The network did not answer. The last answer for this exact question is
	// still a price the shop wrote, and the header says it is a kept one.
	if r.Method == http.MethodGet {
		if ctype, cached, ok := a.readCache(key); ok {
			w.Header().Set("Content-Type", ctype)
			w.Header().Set("X-Osman-Cache", "hit")
			_, _ = w.Write(cached)
			return
		}
	}

	status := http.StatusBadGateway
	if resp != nil {
		status = resp.StatusCode
	}
	http.Error(w, "upstream unavailable", status)
}

// localize points the addresses in an answer at this program, so a photo the
// page asks for later is one this program can keep and serve offline.
func (a *app) localize(body []byte, ctype string) []byte {
	if !(strings.Contains(ctype, "json") || strings.Contains(ctype, "html") || strings.Contains(ctype, "text")) {
		return body
	}
	return bytes.ReplaceAll(body, []byte(a.upstream), []byte(a.local))
}

func cacheKey(uri string) string {
	return fmt.Sprintf("%08x", fnv64(uri))
}

// fnv64 is enough here: the key is a local file name for one question, and a
// collision would only mean one cached answer replacing another.
func fnv64(s string) uint64 {
	const (
		offset = 14695981039346656037
		prime  = 1099511628211
	)
	var h uint64 = offset
	for i := 0; i < len(s); i++ {
		h ^= uint64(s[i])
		h *= prime
	}
	return h
}

func (a *app) writeCache(key, ctype string, body []byte) {
	if len(body) > 8<<20 {
		return
	}
	if err := os.MkdirAll(a.cacheDir, 0o755); err != nil {
		return
	}
	path := filepath.Join(a.cacheDir, key+".bin")
	tmp := path + ".tmp"
	payload := append([]byte(ctype+"\n"), body...)
	if err := os.WriteFile(tmp, payload, 0o644); err != nil {
		return
	}
	if err := os.Rename(tmp, path); err != nil {
		_ = os.Remove(tmp)
		return
	}
	a.prune()
}

func (a *app) readCache(key string) (string, []byte, bool) {
	raw, err := os.ReadFile(filepath.Join(a.cacheDir, key+".bin"))
	if err != nil {
		return "", nil, false
	}
	nl := bytes.IndexByte(raw, '\n')
	if nl < 0 {
		return "", nil, false
	}
	return string(raw[:nl]), raw[nl+1:], true
}

// prune keeps the folder under its budget, oldest first. It runs at most once
// a minute so a scan never waits on it.
func (a *app) prune() {
	a.mu.Lock()
	defer a.mu.Unlock()
	if time.Since(a.prunedAt) < time.Minute {
		return
	}
	a.prunedAt = time.Now()

	type entry struct {
		path string
		size int64
		mod  time.Time
	}
	items, err := os.ReadDir(a.cacheDir)
	if err != nil {
		return
	}
	var files []entry
	var total int64
	for _, it := range items {
		info, err := it.Info()
		if err != nil || info.IsDir() {
			continue
		}
		files = append(files, entry{filepath.Join(a.cacheDir, it.Name()), info.Size(), info.ModTime()})
		total += info.Size()
	}
	if total <= cacheBudget {
		return
	}
	sort.Slice(files, func(i, j int) bool { return files[i].mod.Before(files[j].mod) })
	for _, f := range files {
		if total <= cacheBudget {
			break
		}
		if err := os.Remove(f.path); err == nil {
			total -= f.size
		}
	}
}

// ── the window ─────────────────────────────────────────────────────────────

func listen() (net.Listener, int, error) {
	var lastErr error
	for i := 0; i < portTries; i++ {
		port := firstPort + i
		ln, err := net.Listen("tcp", fmt.Sprintf("127.0.0.1:%d", port))
		if err == nil {
			return ln, port, nil
		}
		lastErr = err
	}
	return nil, 0, lastErr
}

func runningPort() int {
	client := &http.Client{Timeout: 700 * time.Millisecond}
	for i := 0; i < portTries; i++ {
		port := firstPort + i
		resp, err := client.Get(fmt.Sprintf("http://127.0.0.1:%d/healthz", port))
		if err != nil {
			continue
		}
		body, _ := io.ReadAll(io.LimitReader(resp.Body, 64))
		resp.Body.Close()
		if strings.TrimSpace(string(body)) == appName {
			return port
		}
	}
	return 0
}

// win is the window this program opened, and the flag that says the shop asked
// for it to close. The supervisor reads the flag, so closing never fights the
// reopening.
var win = struct {
	mu      sync.Mutex
	cmd     *exec.Cmd
	closing bool
}{}

func setWindow(cmd *exec.Cmd) {
	win.mu.Lock()
	win.cmd = cmd
	win.mu.Unlock()
}

func isClosing() bool {
	win.mu.Lock()
	defer win.mu.Unlock()
	return win.closing
}

// closeScreen is the shop pressing the corner button: the window goes, and the
// program with it, cleanly.
func closeScreen() {
	win.mu.Lock()
	win.closing = true
	cmd := win.cmd
	win.mu.Unlock()

	if cmd != nil && cmd.Process != nil {
		if runtime.GOOS == "windows" {
			// The whole tree: the browser started for the screen may be a
			// parent whose children own the actual window.
			_ = exec.Command("taskkill", "/PID", strconv.Itoa(cmd.Process.Pid), "/T", "/F").Run()
		} else {
			_ = cmd.Process.Kill()
		}
	}
	log.Printf("closed by the shop")
	os.Exit(0)
}

// step is one way to put the screen on this machine, in the order they are
// tried.
type step struct {
	mode string
	exe  string
	args []string
}

// launchPlan is the whole chain, and it is printed by --print-launch so what
// the program will do is a fact rather than a guess.
//
// kiosk first: it is the only mode that fills the screen with no title bar and
// no toolbar. App mode with --start-fullscreen is kept behind it, because it
// is what opened a window (not a fullscreen one) on the shop's machine before,
// and it is better than nothing. The last step is whatever Windows opens a
// link with.
func launchPlan(target string) []step {
	var plan []step
	for _, exe := range browserCandidates() {
		if _, err := os.Stat(exe); err != nil {
			continue
		}
		plan = append(plan,
			step{"kiosk", exe, []string{"--kiosk", target, "--no-first-run", "--no-default-browser-check"}},
			step{"app", exe, []string{"--app=" + target, "--start-fullscreen", "--no-first-run"}})
	}
	return append(plan, step{"default", "rundll32", []string{"url.dll,FileProtocolHandler", target}})
}

// printLaunchChain writes the whole chain, including the paths that are not on
// this machine, so the flags can be read without a Windows box.
func printLaunchChain(target string) {
	n := 0
	for _, exe := range browserCandidates() {
		here := "not here"
		if _, err := os.Stat(exe); err == nil {
			here = "present"
		}
		for _, args := range [][]string{
			{"--kiosk", target, "--no-first-run", "--no-default-browser-check"},
			{"--app=" + target, "--start-fullscreen", "--no-first-run"},
		} {
			n++
			mode := "kiosk"
			if strings.HasPrefix(args[0], "--app=") {
				mode = "app"
			}
			fmt.Printf("%d. %-6s %s  [%s]  %s\n", n, mode, exe, here, strings.Join(args, " "))
		}
	}
	n++
	fmt.Printf("%d. %-6s rundll32  [always]  url.dll,FileProtocolHandler %s\n", n, "default", target)
}

func openWindow(target string) {
	if runtime.GOOS != "windows" {
		log.Printf("no window on %s — the screen is at %s", runtime.GOOS, target)
		return
	}
	for _, s := range launchPlan(target) {
		cmd := exec.Command(s.exe, s.args...)
		if err := cmd.Start(); err != nil {
			log.Printf("%s: %s did not start (%v)", s.mode, s.exe, err)
			continue
		}
		if s.mode == "default" {
			return
		}
		// A browser that hands the page to an instance that is already running
		// exits at once without ever showing a window. Two seconds tells the
		// two apart, so the next mode in the chain gets its turn.
		done := make(chan error, 1)
		go func(c *exec.Cmd) { done <- c.Wait() }(cmd)
		select {
		case err := <-done:
			log.Printf("%s: %s exited at once (%v), trying the next", s.mode, filepath.Base(s.exe), err)
		case <-time.After(2 * time.Second):
			log.Printf("window: %s, %s", filepath.Base(s.exe), s.mode)
			setWindow(cmd)
			supervise(s, target)
			return
		}
	}
	log.Printf("no browser to open — the screen is at %s", target)
}

// supervise keeps the screen up while the program runs. A clean exit is the
// shop closing the window (Alt+F4 on a kiosk window is the way out), and that
// is respected: the program stops with it. A window that falls over comes back.
func supervise(s step, target string) {
	for i := 0; i < 5; i++ {
		if isClosing() {
			return
		}
		cmd := exec.Command(s.exe, s.args...)
		if err := cmd.Start(); err != nil {
			return
		}
		setWindow(cmd)
		err := cmd.Wait()
		if err == nil || isClosing() {
			return // closed on purpose
		}
		log.Printf("the window closed badly (%v), opening it again", err)
		time.Sleep(3 * time.Second)
	}
}

func browserCandidates() []string {
	var out []string
	for _, env := range []string{"ProgramFiles(x86)", "ProgramFiles", "LOCALAPPDATA"} {
		dir := os.Getenv(env)
		if dir == "" {
			continue
		}
		out = append(out,
			filepath.Join(dir, `Microsoft\Edge\Application\msedge.exe`),
			filepath.Join(dir, `Google\Chrome\Application\chrome.exe`))
	}
	return out
}

// ── starting with Windows, and the shortcut on the desktop ─────────────────

func (a *app) installOnce() {
	marker := filepath.Join(a.cacheDir, "setup.done")
	if _, err := os.Stat(marker); err == nil {
		return
	}
	exe, err := os.Executable()
	if err != nil {
		return
	}
	a.setAutostart(exe)
	a.makeShortcut(exe)
	if err := os.MkdirAll(a.cacheDir, 0o755); err == nil {
		_ = os.WriteFile(marker, []byte(time.Now().Format(time.RFC3339)), 0o644)
	}
}

func (a *app) setAutostart(exe string) {
	// HKCU, so this never asks for an administrator.
	err := exec.Command("reg", "add",
		`HKCU\Software\Microsoft\Windows\CurrentVersion\Run`,
		"/v", appName, "/t", "REG_SZ", "/d", `"`+exe+`" --boot`, "/f").Run()
	if err != nil {
		log.Printf("autostart not written: %v", err)
	}
}

func (a *app) makeShortcut(exe string) {
	dir := filepath.Dir(exe)
	script := fmt.Sprintf(
		`$s=(New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) '%s'));`+
			`$s.TargetPath='%s';$s.WorkingDirectory='%s';$s.IconLocation='%s,0';$s.Description='%s';$s.Save()`,
		shortcutName, exe, dir, exe, shortcutName)
	if err := exec.Command("powershell", "-NoProfile", "-NonInteractive", "-Command", script).Run(); err != nil {
		log.Printf("shortcut not written: %v", err)
	}
}

const shortcutName = "عثمان ماركت — شاشة الأسعار.lnk"

// ── small things ───────────────────────────────────────────────────────────

func copyHeaders(dst, src http.Header) {
	for name, values := range src {
		switch name {
		case "Accept-Encoding", "Host", "Connection", "Content-Length":
			continue
		}
		for _, v := range values {
			dst.Add(name, v)
		}
	}
}

func cacheDir() (string, error) {
	if dir := os.Getenv("OSMAN_CACHE_DIR"); dir != "" {
		return dir, nil
	}
	if runtime.GOOS == "windows" {
		if local := os.Getenv("LOCALAPPDATA"); local != "" {
			return filepath.Join(local, appName, "cache"), nil
		}
	}
	base, err := os.UserCacheDir()
	if err != nil {
		return "", err
	}
	return filepath.Join(base, appName, "cache"), nil
}

func envOr(name, fallback string) string {
	if v := os.Getenv(name); v != "" {
		return v
	}
	return fallback
}
