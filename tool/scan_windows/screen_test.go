package main

import "testing"

func TestFrameStyleRemovesChrome(t *testing.T) {
	// WS_OVERLAPPEDWINDOW, what the WebView2 host creates the window with.
	const overlappedWindow = 0x00CF0000
	got := frameStyle(overlappedWindow)
	want := uintptr(0x00080000) // WS_SYSMENU is all that is left
	if got != want {
		t.Fatalf("frameStyle(%#x) = %#x, want %#x", overlappedWindow, got, want)
	}
	for _, bit := range []uintptr{wsCaption, wsThickFrame, wsMinimizeBox, wsMaximizeBox} {
		if got&bit != 0 {
			t.Fatalf("bit %#x still set in %#x", bit, got)
		}
	}
}

func TestScreenBoundsUsesTheWholeMonitor(t *testing.T) {
	cases := []struct {
		name       string
		rect       screenRect
		x, y, w, h uintptr
	}{
		{"primary 1920x1080 at the origin", screenRect{0, 0, 1920, 1080}, 0, 0, 1920, 1080},
		{"a monitor to the left, negative x", screenRect{-1920, 0, 0, 1080}, ^uintptr(1919), 0, 1920, 1080},
		{"a monitor above, negative y", screenRect{0, -1080, 1920, 0}, 0, ^uintptr(1079), 1920, 1080},
		{"4K", screenRect{0, 0, 3840, 2160}, 0, 0, 3840, 2160},
	}
	for _, c := range cases {
		x, y, w, h := screenBounds(c.rect)
		if x != c.x || y != c.y || w != c.w || h != c.h {
			t.Errorf("%s: got (%d,%d,%d,%d), want (%d,%d,%d,%d)", c.name, x, y, w, h, c.x, c.y, c.w, c.h)
		}
	}
}
