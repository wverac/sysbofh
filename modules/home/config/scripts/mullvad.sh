#!/usr/bin/env bash

MULLVAD_BIN="$(command -v mullvad)"

# If mullvad is missing, VPN is off
[[ -x "$MULLVAD_BIN" ]] || {
  printf '\e[31m%s\e[0m' "󰦞"
  exit 0
}

# Check mullvad status - the first line carries the tunnel state
vpn_state="$("$MULLVAD_BIN" status 2>/dev/null | head -n 1 | awk '{print $1}')"

if [[ "$vpn_state" != "Connected" ]]; then
  printf '\e[31m%s\e[0m' "󰦞"
else
  echo -n ""
fi

exit 0
