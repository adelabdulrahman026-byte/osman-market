#!/usr/bin/env bash
# Drives the installed customer demo app on a 1080x1920 emulator with fixed tap coordinates
# (UI dumps fail while Flutter animates) and saves screenshots plus a screen recording to evidence/.
set -u
PKG=com.osmanmarket.osman_market
OUT=${1:-evidence}; mkdir -p "$OUT"; LOG="$OUT/walkthrough-log.txt"; : > "$LOG"
shot(){ adb shell screencap -p /sdcard/s.png && adb pull /sdcard/s.png "$OUT/$1.png" >/dev/null; echo "shot $1" >> "$LOG"; }
tap(){ adb shell input tap "$1" "$2"; echo "tap $1 $2 ($3)" >> "$LOG"; sleep "${4:-2}"; }
txt(){ adb shell input text "$1"; sleep 1; }
hide_kb(){ if adb shell dumpsys input_method | grep -q 'mInputShown=true'; then adb shell input keyevent 4; sleep 1.5; fi; }
adb shell pm grant $PKG android.permission.ACCESS_FINE_LOCATION >> "$LOG" 2>&1
adb shell pm grant $PKG android.permission.ACCESS_COARSE_LOCATION >> "$LOG" 2>&1
adb shell settings put secure location_mode 3 >> "$LOG" 2>&1
adb emu geo fix 29.9187 31.2001 >> "$LOG" 2>&1
( adb shell screenrecord --time-limit 170 --bit-rate 3000000 /sdcard/flow.mp4 >/dev/null 2>&1 & )
sleep 2
shot 01-welcome
sleep 2; shot 01b-welcome-later
tap 540 1521 "create account" 3; shot 02-signup-form-empty
tap 540 913 "name field" 1; txt Othman
tap 540 1065 "phone field" 1; txt 01012345678
tap 540 1218 "password field" 1; txt 123456
hide_kb; shot 03-signup-form-filled
tap 590 1386 "create account button" 1; shot 04a-otp-step-entering; sleep 2; shot 04-otp-step
tap 540 1181 "otp boxes" 1; txt 12345
shot 05a-otp-five-digits
txt 6
sleep 1; shot 05b-otp-complete
sleep 1; shot 05c-otp-submitting
sleep 1; shot 05d-otp-success
sleep 5; shot 06-after-confirm
adb emu geo fix 29.9187 31.2001 >> "$LOG" 2>&1
sleep 8; shot 07-home-location-banner
sleep 2; shot 07b-home-stagger
adb shell input swipe 540 1500 540 700 400; sleep 2; shot 07c-home-scrolled
adb shell input swipe 540 700 540 1500 400; sleep 1
tap 738 1690 "categories tab" 3; shot 08-categories
tap 538 1690 "cart tab" 3; shot 09-cart
tap 342 1690 "orders tab" 3; shot 10-orders
sleep 2; shot 10b-orders
tap 142 1690 "account tab" 3; shot 11-account
tap 935 1690 "home tab" 3; shot 12-home-again
adb shell pkill -2 screenrecord >/dev/null 2>&1; sleep 3
adb pull /sdcard/flow.mp4 "$OUT/flow.mp4" >> "$LOG" 2>&1
adb logcat -d -s AndroidRuntime:E flutter:E > "$OUT/android-errors.txt"
