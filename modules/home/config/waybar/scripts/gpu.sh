#!/usr/bin/env bash

IFS=', ' read -r util temp power clock maxclock < <(nvidia-smi --query-gpu=utilization.gpu,temperature.gpu,power.draw,clocks.gr,clocks.max.gr --format=csv,noheader,nounits 2>/dev/null)

if [[ ! $util =~ ^[0-9]+$ ]]; then
  echo '{"text": "N/A", "percentage": 0, "class": "unknown", "tooltip": "GPU data not available"}'
  exit 0
fi

class=""
if (( util >= 90 )); then
  class="critical"
elif (( util >= 70 )); then
  class="warning"
fi

if [[ $power =~ ^[0-9.]+$ ]]; then
  printf -v power '%.1f W' "$power"
else
  power="N/A W"
fi

declare -A sm
while read -r _ pid _ use _; do
  [[ $pid =~ ^[0-9]+$ && $use =~ ^[0-9]+$ ]] && (( use > 0 )) || continue
  name=$(cat "/proc/$pid/comm" 2>/dev/null) || continue
  dir=$(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null | grep -oP -- '--user-data-dir=\K.*?(?= --| *$)')
  if [[ -n $dir ]]; then
    name=${dir##*/}
  elif [[ $name == electron || $name == chrome ]]; then
    exe=$(readlink "/proc/$pid/exe" 2>/dev/null)
    pkg=${exe#/nix/store/*-}
    pkg=${pkg%%/*}
    pkg=${pkg%-[0-9]*}
    [[ -n $exe && -n $pkg ]] && name=$pkg
  elif [[ $name == .* ]]; then
    IFS= read -r -d '' name < "/proc/$pid/cmdline"
    name=${name##*/}
  fi
  sm[$name]=$(( ${sm[$name]:-0} + use ))
done < <(nvidia-smi pmon -c 1 -s u 2>/dev/null)

apps=""
while read -r use name; do
  apps+="${apps:+$'\n'}$name ${use}%"
done < <(for n in "${!sm[@]}"; do printf '%s %s\n' "${sm[$n]}" "$n"; done | sort -rn | head -5)

tooltip="GPU ${util}%   ${temp} °C   ${power}   ${clock}/${maxclock} MHz"$'\n\n'"${apps:-No app activity on the GPU}"
tooltip=${tooltip//&/&amp;}
tooltip=${tooltip//</&lt;}
tooltip=${tooltip//>/&gt;}

jq -n -c --arg util "$util" --arg class "$class" --arg tooltip "$tooltip" \
  '{text: $util, percentage: ($util | tonumber), class: $class, tooltip: $tooltip}'
