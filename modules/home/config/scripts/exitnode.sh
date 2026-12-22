#!/usr/bin/env bash

set -o nounset
set -o pipefail

readonly TS_IFACE="tailscale0"
readonly PROBE_V4="1.1.1.1"
readonly PROBE_V6="2606:4700:4700::1111"
readonly ON_ICON=""
readonly OFF_ICON="󰦞"
readonly OFF_COLOR=$'\e[31m'
readonly RESET_COLOR=$'\e[0m'

mode="${1:-}"
reason=""
exit_ip=""
backend=""

fail() {
  reason="$1"
  return 1
}

routed_via_tunnel() {
  [[ " $1 " == *" dev $TS_IFACE "* ]]
}

check() {
  local tool status out line dns_ok=0

  for tool in tailscale jq timeout ip resolvectl; do
    command -v "$tool" >/dev/null 2>&1 || fail "Missing $tool" || return 1
  done

  status="$(timeout 1s tailscale status --json --peers=false 2>/dev/null)" || fail "Tailscale is not responding" || return 1
  [[ -n "$status" ]] || fail "Tailscale is not responding" || return 1

  out="$(jq -r '
    (.ExitNodeStatus.TailscaleIPs[0] // "" | sub("/.*$"; "")),
    (.BackendState // ""),
    (if .BackendState != "Running" then "Tailscale is \(.BackendState // "unknown")"
     elif .Self.Online != true then "This device is offline"
     elif .ExitNodeStatus == null then "Tailscale is connected but has no exit node"
     elif .ExitNodeStatus.Online != true then "Exit node is offline"
     else ([.Health[]? | select(test("exit node"; "i"))] | first // "" | gsub("[\t\n]"; " "))
     end)
  ' <<<"$status" 2>/dev/null)" || fail "Unreadable Tailscale status" || return 1
  { read -r exit_ip; read -r backend; read -r reason; } <<<"$out"
  [[ -z "$reason" ]] || return 1

  out="$(ip -o -4 route get "$PROBE_V4" 2>/dev/null)" || fail "No IPv4 route" || return 1
  routed_via_tunnel "$out" || fail "IPv4 bypasses the exit node" || return 1

  if out="$(ip -o -6 route get "$PROBE_V6" 2>/dev/null)"; then
    if [[ "$out" != blackhole* && "$out" != unreachable* && "$out" != prohibit* ]]; then
      routed_via_tunnel "$out" || fail "IPv6 bypasses the exit node" || return 1
    fi
  fi

  out="$(timeout 1s resolvectl domain 2>/dev/null)" || fail "DNS status unavailable" || return 1
  while IFS= read -r line; do
    [[ " $line " == *" ~. "* ]] || continue
    if [[ "$line" == *"($TS_IFACE):"* ]]; then
      dns_ok=1
    else
      fail "DNS bypasses the exit node" || return 1
    fi
  done <<<"$out"
  ((dns_ok)) || fail "DNS bypasses the exit node" || return 1

  return 0
}

if check; then
  ok=1
else
  ok=0
fi

if [[ "$mode" != "--waybar" ]]; then
  if ((ok)); then
    printf '%s' "$ON_ICON"
  else
    printf '%s%s%s' "$OFF_COLOR" "$OFF_ICON" "$RESET_COLOR"
  fi
  exit 0
fi

node="none"
if [[ -n "$exit_ip" ]]; then
  node="$(timeout 1s tailscale whois --json "$exit_ip" 2>/dev/null | jq -r '
    ((.Node.Name // "") | split(".") | .[0] // "") as $name
    | (.Node.Hostinfo.Location // {}) as $loc
    | if $name == "" then "unknown"
      elif ($loc.City // "") != "" then "\($name) (\($loc.City), \($loc.Country // $loc.CountryCode // "?"))"
      else $name end
  ' 2>/dev/null)" || node="unknown"
  [[ -n "$node" ]] || node="unknown"
fi

if ((ok)); then
  icon="$ON_ICON"
  class="vpn-on"
  state="Protected"
else
  icon="$OFF_ICON"
  class="vpn-off"
  state="Not protected: $reason"
fi

tooltip="$state"
if [[ "$backend" == "Running" ]]; then
  tooltip+=$'\n'"Exit node: $node"
elif [[ -n "$exit_ip" ]]; then
  tooltip+=$'\n'"Last exit node: $node"
fi

jq -cn --arg text "$icon" --arg class "$class" --arg tooltip "$tooltip" '{
  text: $text,
  class: $class,
  tooltip: ($tooltip | gsub("&"; "&amp;") | gsub("<"; "&lt;") | gsub(">"; "&gt;"))
}'
