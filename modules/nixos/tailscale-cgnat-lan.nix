{pkgs, ...}: let
  lanRuleTag = "ts-cgnat-lan";
  checkInterval = 15;
  fastInterval = 2;
  fastPasses = 5;
in {
  systemd.services.tailscale-cgnat-lan = {
    description = "Tailscale CGNAT LAN ingress";
    wantedBy = ["multi-user.target"];
    after = ["tailscaled.service"];
    wants = ["tailscaled.service"];
    path = [pkgs.iproute2 pkgs.nftables];

    serviceConfig = {
      Type = "simple";
      Restart = "always";
      RestartSec = 5;
    };

    script = ''
      ensure_lan_ingress() {
        nft list chain ip filter ts-input >/dev/null 2>&1 || return 0
        existing="$(nft -a list chain ip filter ts-input 2>/dev/null | grep '${lanRuleTag}' || true)"

        printf '%s\n' "$existing" \
          | sed -n 's|^[[:space:]]*iifname "\([^"]\+\)" ip saddr \([0-9./]\+\) .*# handle \([0-9]\+\)$|\1 \2 \3|p' \
          | while read -r dev subnet handle; do
              printf '%s\n' "$lan_links" | grep -qx "$subnet $dev" \
                || nft delete rule ip filter ts-input handle "$handle" 2>/dev/null || true
            done

        printf '%s\n' "$lan_links" \
          | while read -r subnet dev; do
              [ -n "$subnet" ] || continue
              printf '%s\n' "$existing" | grep -qF "iifname \"$dev\" ip saddr $subnet " \
                || nft insert rule ip filter ts-input iifname "$dev" ip saddr "$subnet" counter return comment '"${lanRuleTag}"' 2>/dev/null || true
            done
      }

      last_lan=""
      fast=0
      while :; do
        lan_links="$(ip -4 route show proto kernel scope link 2>/dev/null \
          | sed -n 's|^\(100\.[0-9.]\+/[0-9]\+\) dev \([^ ]\+\).*|\1 \2|p' \
          | while read -r subnet dev; do [ "$dev" = "tailscale0" ] || echo "$subnet $dev"; done \
          | sort)"
        if [ "$lan_links" != "$last_lan" ]; then
          last_lan="$lan_links"
          fast=${toString fastPasses}
        fi

        ensure_lan_ingress || true

        if [ "$fast" -gt 0 ]; then
          fast=$((fast - 1))
          sleep ${toString fastInterval}
        else
          sleep ${toString checkInterval}
        fi
      done
    '';

    preStop = ''
      nft -a list chain ip filter ts-input 2>/dev/null \
        | sed -n 's|^.*${lanRuleTag}.*# handle \([0-9]\+\)$|\1|p' \
        | while read -r h; do
            nft delete rule ip filter ts-input handle "$h" 2>/dev/null || true
          done || true
    '';
  };
}
