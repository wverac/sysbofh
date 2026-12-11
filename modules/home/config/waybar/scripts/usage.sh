#!/usr/bin/env bash
# Waybar module: CPU or memory usage, with the top 5 apps in the tooltip.
# Usage: usage.sh cpu|memory

mode=$1

# App name for a pid without forking: Electron/Chromium profile dir, Nix store package
# for electron/chrome, unwrapped argv0 for Nix wrappers, script name for Node processes
# renamed MainThread, comm otherwise.
app() {
  local comm cmd pkg
  { read -r comm < "/proc/$1/comm" && mapfile -d '' cmd < "/proc/$1/cmdline"; } 2>/dev/null || return 1
  cmd="${cmd[*]}"
  if [[ $cmd =~ --user-data-dir=(([^ ]| [^-])*) ]]; then
    REPLY=${BASH_REMATCH[1]##*/}
  elif [[ ($comm == electron || $comm == chrome) && $cmd == /nix/store/* ]]; then
    pkg=${cmd#/nix/store/*-}
    pkg=${pkg%%/*}
    REPLY=${pkg%-[0-9]*}
  elif [[ $comm == .* && -n $cmd ]]; then
    REPLY=${cmd%% *}
    REPLY=${REPLY##*/}
  elif [[ $comm == MainThread && ( ${cmd%% *} == node || ${cmd%% *} == */node ) ]]; then
    REPLY=${cmd#* }
    REPLY=${REPLY%% *}
    REPLY=${REPLY##*/}
    [[ -n $REPLY && $REPLY != -* ]] || REPLY=$comm
  else
    REPLY=$comm
  fi
}

if [[ $mode == cpu ]]; then
  # Second top frame: overall usage (iowait counted as idle, as Waybar does),
  # then pid and %CPU (100 = one core) of each busy process.
  mapfile -t data < <(top -b -n 2 -d 0.5 -w 512 2>/dev/null | awk '
    /^top - / {f++}
    f == 2 && /^%Cpu/ {
      match($0, /[0-9.]+ id/); id = substr($0, RSTART, RLENGTH - 3)
      match($0, /[0-9.]+ wa/); wa = substr($0, RSTART, RLENGTH - 3)
      printf "%.0f\n", 100 - id - wa
    }
    f == 2 && $1 ~ /^[0-9]+$/ && $9 > 0 {print $1, $9}')
  [[ ${data[0]} =~ ^-?[0-9]+$ ]] || { echo '{"text": "N/A", "percentage": 0, "class": "unknown", "tooltip": "CPU data not available"}'; exit 0; }
  usage=${data[0]#-}
  read -r load _ < /proc/loadavg
  header="CPU ${usage}%   load ${load}"
  warn=70
  crit=90
  scale=$(nproc)
  unit=cpu
  data=("${data[@]:1}")
else
  read -r total avail < <(awk '/^MemTotal:/ {t = $2} /^MemAvailable:/ {a = $2} END {print t, a}' /proc/meminfo)
  [[ $total =~ ^[0-9]+$ && $avail =~ ^[0-9]+$ ]] || { echo '{"text": "N/A", "percentage": 0, "class": "unknown", "tooltip": "Memory data not available"}'; exit 0; }
  usage=$(( (total - avail) * 100 / total ))
  header=$(awk -v u=$(( total - avail )) -v t="$total" -v p="$usage" 'BEGIN {printf "RAM %.1f/%.1f GiB   %d%%", u / 1048576, t / 1048576, p}')
  warn=75
  crit=90
  scale=1
  unit=kib
  mapfile -t data < <(ps -eo pid=,rss=)
fi

class=""
if (( usage >= crit )); then
  class="critical"
elif (( usage >= warn )); then
  class="warning"
fi

apps=$(for line in "${data[@]}"; do
    read -r pid value <<< "$line"
    app "$pid" && printf '%s\t%s\n' "$REPLY" "$value"
  done | awk -F'\t' -v scale="$scale" -v unit="$unit" '
    {sum[$1] += $2}
    END {
      for (n in sum) {
        v = sum[n] / scale
        if (unit == "cpu") s = sprintf("%.1f%%", v)
        else if (v >= 1048576) s = sprintf("%.1f GiB", v / 1048576)
        else s = sprintf("%d MiB", v / 1024)
        printf "%f\t%s %s\n", v, n, s
      }
    }' | sort -t$'\t' -k1,1 -rn | head -5 | cut -f2)

tooltip="${header}"$'\n\n'"${apps:-No app activity}"
tooltip=${tooltip//&/&amp;}
tooltip=${tooltip//</&lt;}
tooltip=${tooltip//>/&gt;}

jq -n -c --arg usage "$usage" --arg class "$class" --arg tooltip "$tooltip" \
  '{text: $usage, percentage: ($usage | tonumber), class: $class, tooltip: $tooltip}'
