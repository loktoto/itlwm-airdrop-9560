#!/bin/bash
# doctor.sh — read-only health check for the AC 9560 AirDrop setup.
# Usage:  bash tools/doctor.sh        (some checks improve with sudo)
# Exit:   0 = core checks pass, 1 = a core check failed (driver/AWDL missing)
# Changes nothing. Safe to run anytime.
set -u

FAIL=0
pass() { printf "  PASS  %s\n" "$*"; }
warn() { printf "  WARN  %s\n" "$*"; }
fail() { printf "  FAIL  %s\n" "$*"; FAIL=1; }
info() { printf "  INFO  %s\n" "$*"; }

echo "== itlwm-airdrop-9560 doctor =="
echo "   $(date '+%Y-%m-%d %H:%M %Z')  $(sw_vers -productVersion 2>/dev/null) ($(uname -m 2>/dev/null))"
echo

echo "[driver]"
if kextstat 2>/dev/null | grep -qi "AirportItlwm"; then
  V="$(kextstat 2>/dev/null | grep -i AirportItlwm | sed -n 's/.*(\([0-9.]*\)).*/\1/p' | head -1)"
  pass "AirportItlwm loaded (version ${V:-unknown})"
else
  fail "AirportItlwm NOT loaded — check Kernel>Add enabled entry and MinKernel/MaxKernel"
fi
if kextstat 2>/dev/null | grep -qi "BlueToolFixup"; then
  pass "BlueToolFixup loaded (BLE discovery for AirDrop)"
else
  warn "BlueToolFixup not loaded — install the packaged companion (see README)"
fi
if kextstat 2>/dev/null | grep -qi "com.apple.driver.AppleAirPortBrcm4360\|BrcmPCIE"; then
  info "Broadcom AirPort driver also present (normal on some configs)"
fi

echo
echo "[AWDL interface]"
if ifconfig awdl0 >/dev/null 2>&1; then
  if ifconfig awdl0 2>/dev/null | grep -q "status: active"; then
    pass "awdl0 active"
  else
    warn "awdl0 exists but not active — enable AirDrop in Finder > Go > AirDrop"
  fi
else
  fail "awdl0 missing — AWDL is not up (driver or boot-arg problem)"
fi

echo
echo "[boot arguments]"
BA="$(nvram boot-args 2>/dev/null | sed 's/^boot-args[[:space:]]*//')"
case "$BA" in
  *-itlawdl*) pass "boot-args contain -itlawdl" ;;
  *) warn "boot-args missing -itlawdl (add it per README, then reboot)" ;;
esac
case "$BA" in
  *itlwm_cc=*) info "itlwm_cc set: $(echo "$BA" | grep -o 'itlwm_cc=[A-Za-z0-9]*')" ;;
  *) warn "itlwm_cc not set — card may learn a wrong country (slow AirDrop). See README > AirDrop speed" ;;
esac

echo
echo "[Wi-Fi / country / channel] (needs sudo for full detail)"
WD="$(wdutil info 2>/dev/null || true)"
if [ -n "$WD" ]; then
  CC="$(printf '%s\n' "$WD" | grep -i "Country Code" | awk '{print $NF}' | head -1)"
  CH="$(printf '%s\n' "$WD" | grep -i "^    Channel" | awk '{print $NF}' | head -1)"
  RSSI="$(printf '%s\n' "$WD" | grep -i "RSSI" | awk '{print $NF}' | head -1)"
  [ -n "$CC" ] && info "Country Code: $CC"
  [ -n "$CH" ] && info "AP channel:   $CH"
  [ -n "$RSSI" ] && info "RSSI:         $RSSI dBm"
  case "$CC" in
    ""|US) warn "Country is US/unknown — if you are not in the US, set itlwm_cc (see README)" ;;
    *) pass "Country looks explicitly set ($CC)" ;;
  esac
else
  info "wdutil unavailable without sudo — re-run with: sudo bash tools/doctor.sh"
fi

echo
if [ "$FAIL" = 0 ]; then
  echo "RESULT: core checks PASS (address WARNs above for best AirDrop speed)"
else
  echo "RESULT: core checks FAIL — fix FAIL items before testing AirDrop"
fi
exit "$FAIL"
