package main

// The arithmetic behind the fullscreen window, kept out of the Windows-only
// file so it can be tested on the machine that builds the program.

const (
	wsCaption     = 0x00C00000
	wsThickFrame  = 0x00040000
	wsMinimizeBox = 0x00020000
	wsMaximizeBox = 0x00010000
)

// frameStyle drops the frame a window is created with: the caption (and with
// it the title bar and the close button), the thick resizing border, and the
// minimize and maximize boxes. What is left is a window with no chrome at all.
func frameStyle(style uintptr) uintptr {
	return style &^ (wsCaption | wsThickFrame | wsMinimizeBox | wsMaximizeBox)
}

// screenRect is a monitor rectangle in the same layout Windows uses.
type screenRect struct {
	left, top, right, bottom int32
}

// screenBounds turns a monitor rectangle into what SetWindowPos wants. The
// monitor's full rect is used, not its work area, so the window covers the
// taskbar too. A monitor to the left of the primary one has negative
// coordinates, which is why the values go through the signed type: converting
// a negative int32 to uintptr gives the two's-complement value Windows reads
// as a negative coordinate.
func screenBounds(r screenRect) (x, y, width, height uintptr) {
	return uintptr(r.left), uintptr(r.top), uintptr(r.right - r.left), uintptr(r.bottom - r.top)
}
