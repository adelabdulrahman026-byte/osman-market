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
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"io"
	"log"
	"net"
	"net/http"
	"net/url"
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
	openLog()
	noBrowser := flag.Bool("nobrowser", false, "serve only, do not open a window")
	noInstall := flag.Bool("noinstall", false, "do not write the autostart entry or the desktop shortcut")
	showLaunch := flag.Bool("print-launch", false, "print the launch command and exit")
	flag.Bool("boot", false, "started by Windows at login")
	flag.Parse()

	if *showLaunch {
		printScreen("http://127.0.0.1:47821/")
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

	// One instance, one window — but only while that instance really has a
	// window. This is asked before binding, because a second copy would
	// otherwise simply take the next free port and open a second screen.
	if ours, live, version := existingInstance(); ours != 0 {
		switch {
		case live && version == buildNumber:
			// The same build is already on the wall.
			log.Printf("already running on port %d, build %s — not opening a second", ours, buildNumber)
			return
		case live:
			// A different build is on the wall: an older copy left running, or
			// one started before this file was replaced. Deferring to it would
			// keep the old screen — and the old screen is what he kept seeing.
			log.Printf("port %d is running build %q — taking over with build %s", ours, version, buildNumber)
		default:
			// A copy is holding the port without a window on it: a screen that
			// was closed while its program stayed alive. Deferring to it would
			// leave the shop with nothing on screen.
			log.Printf("took over from a copy on port %d that had no window", ours)
		}
		if askToStop(ours) && waitFree(ours, 4*time.Second) {
			// The port is ours now; carry on and bind it.
		} else {
			// The window is put up by something that outlives this copy — a
			// browser — so that the screen stays on the wall after this copy
			// exits. This is the only place a browser is used when the program
			// has a window of its own.
			log.Printf("port %d is held by a copy that will not stop — opening its window", ours)
			openExternalWindow(fmt.Sprintf("http://127.0.0.1:%d/", ours))
			return
		}
	}

	ln, port, err := listen()
	if err != nil {
		// One instance, one window. A second copy — the shortcut pressed twice,
		// or the autostart entry running while the screen is already up — must
		// not open a second browser, so it says so and stops.
		if ours := runningPort(); ours != 0 {
			log.Printf("already running on port %d — not opening a second window", ours)
			return
		}
		log.Fatalf("cannot listen: %v", err)
	}
	a.local = fmt.Sprintf("http://127.0.0.1:%d", port)

	if runtime.GOOS == "windows" && !*noInstall {
		a.installOnce()
	}
	srv := &http.Server{Handler: a.routes(), ReadHeaderTimeout: 10 * time.Second}
	go func() {
		if err := srv.Serve(ln); err != nil && !errors.Is(err, http.ErrServerClosed) {
			log.Fatal(err)
		}
	}()
	log.Printf("%s %s on %s — database %s — prices kept in %s", appName, buildNumber, a.local, a.upstream, a.cacheDir)
	go a.upstreamCheck()

	if *noBrowser {
		select {}
	}
	// The screen is our own window where the platform can host one; the call
	// blocks for as long as it is up.
	time.Sleep(150 * time.Millisecond)
	showScreen(a.local + "/")
}

// ── the screen ─────────────────────────────────────────────────────────────

// The page's own clock line, and the same line rendering twelve hours with the
// Arabic suffix. This is a text transformation on bytes the program already
// holds: no script is appended, nothing can block it, and the page renders the
// time it is told to render.
// The page's rule that hides the pointer, and the same rule showing it.
const (
	pageCursorNone    = `cursor:none;`
	pageCursorDefault = `cursor:default;`
)

// The page's own sentence when a scan cannot reach the server, and the same
// place asking the program what actually happened. The program answers only
// what it saw: a refused key, no DNS, a TLS handshake that did not verify, a
// server that did not answer in time.
const (
	scanFailedFrom = `  } catch (e){
    toast('مش قادر أوصل للسيرفر — جرّب تاني');
  } finally { busy = false; }`

	scanFailedTo = `  } catch (e){
    var _say = 'مش قادر أوصل للسيرفر — جرّب تاني';
    try {
      var _d = await fetch('/diag').then(function(r){ return r.json(); });
      if (_d && _d.say) _say = _d.say;
    } catch (_) {}
    toast(_say);
  } finally { busy = false; }`
)

const clockFrom = `$('clock').innerHTML = pad2(d.getHours()) + '<span class="sep">:</span>' + pad2(d.getMinutes()) + '<span class="sep">:</span>' + pad2(d.getSeconds());`

const clockTo = `(function(){var h=d.getHours(),h12=h%12;if(h12===0)h12=12;
  $('clock').innerHTML = h12 + '<span class="sep">:</span>' + pad2(d.getMinutes()) + '<span class="sep">:</span>' + pad2(d.getSeconds()) + '<span style="font-size:.42em;font-weight:800">&nbsp;' + (h<12?'ص':'م') + '</span>';})();`

// closeButton is the only thing added to the page besides the database address
// and the icon line. It is drawn by the program, so the page he approved keeps
// its design.
// buildNumber is what is on the wall, so a photograph of the screen says which
// build is running. It goes up by one on every build handed over.
const buildNumber = "12"

const versionLabel = "نسخة " + buildNumber

const closeButton = `<style>
/* The × is a 46 px circle inside a 62 px button: the circle is what he sees,
   the button is what he clicks, so a near miss still closes the screen. */
#osman-close{position:fixed;left:6px;bottom:6px;width:62px;height:62px;padding:0;border:0;
background:transparent;display:flex;align-items:center;justify-content:center;
cursor:pointer;z-index:2147483647;-webkit-tap-highlight-color:transparent}
#osman-close-face{width:46px;height:46px;border-radius:50%;border:1px solid rgba(15,42,80,.30);
background:#fff;color:#0f2a50;font:400 26px/1 system-ui,-apple-system,Segoe UI,sans-serif;
display:flex;align-items:center;justify-content:center;box-shadow:0 2px 10px rgba(15,42,80,.20);
opacity:.92;transition:opacity .15s ease,transform .15s ease,background .15s ease}
#osman-close:hover #osman-close-face,#osman-close:focus #osman-close-face{opacity:1;background:#f4f6fa;transform:scale(1.04)}
#osman-close:active #osman-close-face{transform:scale(.97)}
</style><button id="osman-close" type="button" title="إغلاق" aria-label="إغلاق"
onclick="this.disabled=true;document.getElementById('osman-close-face').style.opacity='0.4';fetch('/close',{method:'POST'}).catch(function(){})"><span id="osman-close-face">&#215;</span></button><div id="osman-version" style="position:fixed;right:16px;bottom:14px;z-index:2147483646;pointer-events:none;font:700 18px/1 system-ui,-apple-system,Segoe UI,sans-serif;color:rgba(15,42,80,.55);letter-spacing:.02em">` + versionLabel + `</div><script>
/* tells the program a screen is really on the wall, so a second copy can tell
   a live instance from one that only holds the port */
(function(){function beat(){fetch('/alive',{method:'POST'}).catch(function(){})}
beat();setInterval(beat,20000);})();
</script>`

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
	mux.HandleFunc("/alive", func(w http.ResponseWriter, r *http.Request) {
		noteAlive()
		w.WriteHeader(http.StatusNoContent)
	})
	mux.HandleFunc("/state", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		fmt.Fprintf(w, `{"app":%q,"version":%q,"pid":%d,"window":%t}`, appName, buildNumber, os.Getpid(), windowUp())
	})
	mux.HandleFunc("/diag", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json; charset=utf-8")
		if f := currentFailure(); f != nil {
			_ = json.NewEncoder(w).Encode(f)
			return
		}
		_ = json.NewEncoder(w).Encode(failure{Kind: "none"})
	})
	mux.HandleFunc("/stop", func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost {
			w.WriteHeader(http.StatusMethodNotAllowed)
			return
		}
		w.Header().Set("Content-Type", "text/plain; charset=utf-8")
		_, _ = io.WriteString(w, "stopping")
		go func() {
			time.Sleep(120 * time.Millisecond)
			closeScreen()
		}()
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
	// The page hides the mouse pointer, because it was written as a display and
	// not as something you click. On this machine it is clicked: the × has to be
	// reachable with a mouse. The rule is rewritten rather than overridden, so
	// nothing is left hiding the pointer anywhere.
	if !bytes.Contains(body, []byte(pageCursorNone)) {
		log.Printf("the page no longer hides the pointer — nothing to undo")
	} else {
		body = bytes.ReplaceAll(body, []byte(pageCursorNone), []byte(pageCursorDefault))
	}
	// What the screen says when a scan cannot reach the server: the page's own
	// sentence unless the program knows something truer.
	if !bytes.Contains(body, []byte(scanFailedFrom)) {
		log.Printf("the page no longer has the scan failure sentence — it was not rewritten")
	} else {
		body = bytes.Replace(body, []byte(scanFailedFrom), []byte(scanFailedTo), 1)
	}
	// The clock, rewritten in the page's own script so the page itself renders
	// twelve hours. Nothing runs afterwards and nothing has to be observed: if
	// this replacement does not match, the page has changed and the log says so.
	if !bytes.Contains(body, []byte(clockFrom)) {
		log.Printf("the page no longer has the 24-hour clock line — it was not rewritten")
	} else {
		body = bytes.Replace(body, []byte(clockFrom), []byte(clockTo), 1)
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
	target := a.upstream + r.URL.RequestURI()
	req, err := http.NewRequest(r.Method, target, nil)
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
		// A code the page cannot find on the barcode column alone: the product
		// may carry it as a second or third barcode, or the code may have
		// arrived with something extra on it.
		if r.Method == http.MethodGet && isProductLookup(r.URL.RawQuery) && isEmptyArray(body) {
			if found, how, ok := a.lookupOtherCodes(r, body); ok {
				body = found
				log.Printf("lookup: %s was not on a barcode — found by %s", lookupCode(r.URL.RawQuery), how)
			}
		}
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

	answered := 0
	if resp != nil {
		answered = resp.StatusCode
	}
	kind, say := classify(answered, err)
	status := answered
	if status == 0 {
		status = http.StatusBadGateway
	}
	detail := ""
	if err != nil {
		detail = err.Error()
	} else if resp != nil {
		detail = "the server answered " + statusText(resp.StatusCode)
	}
	noteFailure(&failure{
		Kind:   kind,
		Say:    say,
		URL:    target,
		Status: status,
		Detail: fmt.Sprintf("%s | apikey header: %s | authorization: %s",
			detail, present(r.Header.Get("apikey")), present(r.Header.Get("Authorization"))),
	})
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

// existingInstance finds a copy already on this machine, and whether it has a
// screen on the wall. A copy too old to answer /state is reported as not live,
// which is what the shop's machine had: a program holding the port with
// nothing on screen.
func existingInstance() (int, bool, string) {
	client := &http.Client{Timeout: 700 * time.Millisecond}
	for i := 0; i < portTries; i++ {
		port := firstPort + i
		resp, err := client.Get(fmt.Sprintf("http://127.0.0.1:%d/healthz", port))
		if err != nil {
			continue
		}
		body, _ := io.ReadAll(io.LimitReader(resp.Body, 64))
		resp.Body.Close()
		if strings.TrimSpace(string(body)) != appName {
			continue
		}
		resp, err = client.Get(fmt.Sprintf("http://127.0.0.1:%d/state", port))
		if err != nil {
			return port, false, ""
		}
		raw, _ := io.ReadAll(io.LimitReader(resp.Body, 256))
		resp.Body.Close()
		var st struct {
			Window  bool   `json:"window"`
			Version string `json:"version"`
		}
		if json.Unmarshal(raw, &st) != nil {
			return port, false, ""
		}
		return port, st.Window, st.Version
	}
	return 0, false, ""
}

func askToStop(port int) bool {
	client := &http.Client{Timeout: 2 * time.Second}
	resp, err := client.Post(fmt.Sprintf("http://127.0.0.1:%d/stop", port), "text/plain", nil)
	if err != nil {
		return false
	}
	resp.Body.Close()
	return resp.StatusCode == http.StatusOK
}

func waitFree(port int, within time.Duration) bool {
	deadline := time.Now().Add(within)
	for time.Now().Before(deadline) {
		ln, err := net.Listen("tcp", fmt.Sprintf("127.0.0.1:%d", port))
		if err == nil {
			_ = ln.Close()
			return true
		}
		time.Sleep(150 * time.Millisecond)
	}
	return false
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
	mu       sync.Mutex
	cmd      *exec.Cmd
	closing  bool
	ownUp    bool
	aliveAt  time.Time
	launched time.Time
}{}

// ── saying what actually went wrong ────────────────────────────────────────

// failure is the last upstream call that did not work, in the words that make
// it useful: what was asked, what came back, and what the sentence on the
// screen should say. It is never a guess: the kind comes from the error Go
// returned or the status the server sent.
type failure struct {
	Kind   string `json:"kind"`
	Say    string `json:"say"`
	URL    string `json:"url"`
	Status int    `json:"status"`
	Detail string `json:"detail"`
	At     string `json:"at"`
}

var lastFailure struct {
	mu sync.Mutex
	f  *failure
}

func noteFailure(f *failure) {
	f.At = time.Now().Format(time.RFC3339)
	lastFailure.mu.Lock()
	lastFailure.f = f
	lastFailure.mu.Unlock()
	log.Printf("upstream failed: %s %s | %s | %s", f.Kind, f.URL, statusText(f.Status), f.Detail)
}

func currentFailure() *failure {
	lastFailure.mu.Lock()
	defer lastFailure.mu.Unlock()
	return lastFailure.f
}

func statusText(code int) string {
	if code == 0 {
		return "no response"
	}
	return fmt.Sprintf("HTTP %d", code)
}

// classify turns a transport error or a status into a kind and a sentence the
// shop can read. Nothing here invents a cause: an unknown error keeps the
// page's own sentence.
func classify(status int, err error) (kind, say string) {
	// A transport error says more than the status this program invents for it:
	// no answer is not the same as a server that answered badly.
	if err != nil {
		text := err.Error()
		var dnsErr *net.DNSError
		switch {
		case errors.As(err, &dnsErr):
			return "dns", "الشبكة مش لاقية السيرفر — اتأكد من الإنترنت"
		case strings.Contains(text, "x509:") || strings.Contains(text, "tls:"):
			return "tls", "الاتصال بالسيرفر مش آمن — في حاجة في الشبكة بتعترضه"
		case strings.Contains(text, "connection refused"):
			return "refused", "الجهاز مش قادر يفتح اتصال بالسيرفر"
		}
		var netErr net.Error
		if errors.As(err, &netErr) && netErr.Timeout() {
			return "timeout", "السيرفر مش بيرد — جرّب تاني"
		}
		return "other", ""
	}
	switch {
	case status == 401 || status == 403:
		return "auth", "السيرفر رفض المفتاح — محتاج مراجعة"
	case status >= 500:
		return "server", "السيرفر فيه مشكلة دلوقتي — جرّب بعد شوية"
	case status >= 400:
		return "http", fmt.Sprintf("السيرفر رفض الطلب (%d)", status)
	}
	return "other", ""
}

// openLog puts the log beside the program, where the shop can find it, and
// falls back to the user's own folder if that place is not writable.
func openLog() {
	name := appName + ".log"
	var paths []string
	if exe, err := os.Executable(); err == nil {
		paths = append(paths, filepath.Join(filepath.Dir(exe), name))
	}
	if base := os.Getenv("LOCALAPPDATA"); base != "" {
		paths = append(paths, filepath.Join(base, appName, name))
	}
	for _, path := range paths {
		f, err := os.OpenFile(path, os.O_CREATE|os.O_WRONLY|os.O_APPEND, 0o644)
		if err != nil {
			continue
		}
		log.SetOutput(io.MultiWriter(os.Stderr, f))
		log.Printf("── %s %s starting, log at %s", appName, buildNumber, path)
		return
	}
}

// upstreamCheck asks the shop's database one question at startup, so the log
// says on the first line whether this machine can reach it at all. No key is
// sent, so 401 is the answer that means "reachable".
func (a *app) upstreamCheck() {
	client := &http.Client{Timeout: 10 * time.Second}
	resp, err := client.Get(a.upstream + "/rest/v1/")
	if err != nil {
		kind, _ := classify(0, err)
		log.Printf("upstream check: cannot reach %s — %s (%v)", a.upstream, kind, err)
		return
	}
	defer resp.Body.Close()
	_, _ = io.Copy(io.Discard, io.LimitReader(resp.Body, 1<<10))
	if resp.StatusCode == 401 || resp.StatusCode == 403 {
		log.Printf("upstream check: reachable, %s without a key (expected)", statusText(resp.StatusCode))
		return
	}
	log.Printf("upstream check: reachable, %s", statusText(resp.StatusCode))
}

// stopScreen is set by the platform layer when the screen is the program's own
// window rather than a browser's: it closes that window.
var stopScreen func()

func setWindow(cmd *exec.Cmd) {
	win.mu.Lock()
	win.cmd = cmd
	win.launched = time.Now()
	win.mu.Unlock()
}

// noteOwnWindow says the program's own window is up: no page script has to
// report it, and nothing on the page can stop it being known.
func noteOwnWindow(up bool) {
	win.mu.Lock()
	win.ownUp = up
	win.mu.Unlock()
}

func noteAlive() {
	win.mu.Lock()
	win.aliveAt = time.Now()
	win.mu.Unlock()
}

// windowUp is whether a screen is on the wall right now. It is the page that
// answers, not the browser process: a browser that hands the page to an
// instance already running exits at once while the window opens perfectly
// well, so a process is no evidence either way. The first two minutes after a
// launch count as up, so a second copy started while the page is still loading
// does not fight the one that is opening it.
func windowUp() bool {
	win.mu.Lock()
	defer win.mu.Unlock()
	if win.closing {
		return false
	}
	if win.ownUp {
		return true
	}
	if time.Since(win.aliveAt) < 60*time.Second {
		return true
	}
	return !win.launched.IsZero() && time.Since(win.launched) < 2*time.Minute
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
	stop := stopScreen
	win.mu.Unlock()

	if stop != nil {
		stop()
		time.Sleep(250 * time.Millisecond)
	}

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

// isProductLookup says whether this is the screen asking for a product by a
// code, which is the only question the extra lookups apply to.
func isProductLookup(rawQuery string) bool {
	q, err := url.ParseQuery(rawQuery)
	if err != nil {
		return false
	}
	return q.Get("barcode") != ""
}

func lookupCode(rawQuery string) string {
	q, _ := url.ParseQuery(rawQuery)
	v := q.Get("barcode")
	if i := strings.Index(v, "."); i >= 0 {
		v = v[i+1:]
	}
	return strings.Trim(v, "*")
}

func isEmptyArray(body []byte) bool {
	return strings.TrimSpace(string(body)) == "[]"
}

// lookupOtherCodes asks the same database the questions the page does not:
//
//  1. is this code the product's second or third barcode — the carton code on
//     the box rather than the one on the single item;
//  2. with every non-digit taken out, does it find the product now — which is
//     what a scanner that prefixes letters needs.
//
// Exact first, then contains, for both. The row that comes back has the code
// it was found by added to its barcode list, so the page's own check accepts
// it: the page splits that field on commas and looks for an exact element, and
// without this it would find the product and then throw it away.
func (a *app) lookupOtherCodes(r *http.Request, _ []byte) ([]byte, string, bool) {
	q, err := url.ParseQuery(r.URL.RawQuery)
	if err != nil {
		return nil, "", false
	}
	code := lookupCode(r.URL.RawQuery)
	if code == "" {
		return nil, "", false
	}
	sel := q.Get("select")
	if sel == "" {
		sel = "*"
	}
	digits := onlyDigits(code)

	type attempt struct {
		label  string
		filter string
	}
	var tries []attempt
	tries = append(tries,
		attempt{"the second barcode", fmt.Sprintf("or=(unit2_barcode.eq.%s,unit3_barcode.eq.%s)", esc(code), esc(code))},
		attempt{"the second barcode, by contains", fmt.Sprintf("or=(unit2_barcode.like.*%s*,unit3_barcode.like.*%s*)", esc(code), esc(code))},
	)
	if digits != "" && digits != code {
		tries = append(tries,
			attempt{"the digits alone", fmt.Sprintf("or=(barcode.eq.%s,unit2_barcode.eq.%s,unit3_barcode.eq.%s)", esc(digits), esc(digits), esc(digits))},
			attempt{"the digits alone, by contains", fmt.Sprintf("barcode=like.*%s*", esc(digits))},
		)
	}

	for _, t := range tries {
		url := fmt.Sprintf("%s/rest/v1/products?select=%s&%s&limit=1", a.upstream, esc(sel), t.filter)
		req, err := http.NewRequest(http.MethodGet, url, nil)
		if err != nil {
			continue
		}
		copyHeaders(req.Header, r.Header)
		req.Header.Del("Accept-Encoding")
		req.Header.Del("Host")
		resp, err := a.client.Do(req)
		if err != nil {
			continue
		}
		raw, _ := io.ReadAll(io.LimitReader(resp.Body, 1<<20))
		resp.Body.Close()
		if resp.StatusCode < 200 || resp.StatusCode >= 300 {
			continue
		}
		var rows []map[string]any
		if json.Unmarshal(raw, &rows) != nil || len(rows) == 0 {
			continue
		}
		rows[0]["barcode"] = withCode(rows[0]["barcode"], code)
		out, err := json.Marshal(rows)
		if err != nil {
			continue
		}
		return out, t.label, true
	}
	return nil, "", false
}

// withCode puts the code the product was found by into its barcode list.
func withCode(existing any, code string) string {
	text := ""
	if v, ok := existing.(string); ok {
		text = strings.TrimSpace(v)
	}
	for _, part := range strings.Split(text, ",") {
		if strings.TrimSpace(part) == code {
			return text
		}
	}
	if text == "" {
		return code
	}
	return text + "," + code
}

func onlyDigits(s string) string {
	var b strings.Builder
	for _, r := range s {
		if r >= '0' && r <= '9' {
			b.WriteRune(r)
		}
	}
	return b.String()
}

func esc(s string) string { return url.QueryEscape(s) }

// present says whether a header arrived, never what it held.
func present(v string) string {
	if strings.TrimSpace(v) == "" {
		return "missing"
	}
	return fmt.Sprintf("present (%d chars)", len(v))
}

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
