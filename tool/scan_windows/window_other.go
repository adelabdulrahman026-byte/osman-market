//go:build !windows

package main

import "log"

// hasOwnWindow says the screen is the program's own window rather than a
// browser's. It is not: this build has no window layer, which is how the same
// server, proxy and cache code is built and tested off Windows.
const hasOwnWindow = false

func showScreen(target string) {
	log.Printf("no window on this platform — the screen is at %s", target)
	select {}
}

func openExternalWindow(target string) {
	log.Printf("no window on this platform — the screen is at %s", target)
}

func printScreen(target string) {
	log.Printf("no window on this platform — the screen is at %s", target)
}
