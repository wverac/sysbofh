{
  config,
  lib,
  pkgs,
  ...
}: let
  normalUsers = lib.attrNames (lib.filterAttrs (_: user: user.isNormalUser) config.users.users);
  tailscaleOperator = lib.head (normalUsers ++ ["root"]);
  acceptDNS =
    if config.services.resolved.enable
    then "true"
    else "false";
  setFlags = config.services.tailscale.extraSetFlags;
  exitNodeFlag = lib.findFirst (lib.hasPrefix "--exit-node=") "--exit-node=" setFlags;
  extraFlags = lib.remove exitNodeFlag setFlags;
in {
  assertions = [
    {
      assertion = lib.length normalUsers == 1;
      message = "The Tailscale module requires exactly one isNormalUser to select its operator.";
    }
  ];

  # services.tailscale already installs the Tailscale CLI.
  environment.systemPackages = [pkgs.trayscale];

  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
    openFirewall = true;
    authKeyFile = config.sops.secrets.tailscaleKey.path;

    extraUpFlags = [
      "--reset"
      "--accept-routes=true"
      "--accept-dns=${acceptDNS}"
      "--advertise-exit-node=false"
      "--operator=${tailscaleOperator}"
      "--shields-up=false"
      "--ssh=false"
    ];

    extraSetFlags = lib.mkIf (!config.services.mullvad-vpn.enable) [
      "--exit-node=auto:any"
      "--exit-node-allow-lan-access=true"
    ];
  };

  systemd.services.tailscale-configure = {
    description = "Apply Tailscale client settings";
    wantedBy = ["multi-user.target"];
    requires = ["tailscaled.service"];
    wants = ["tailscaled-autoconnect.service"];
    after = [
      "sops-nix.service"
      "tailscaled.service"
      "tailscaled-autoconnect.service"
    ];

    serviceConfig.Type = "oneshot";

    script = ''
      tailscale_host="$(${pkgs.coreutils}/bin/tr -d '\r\n' < ${config.sops.secrets.tailscaleHost.path})"
      if [ -z "$tailscale_host" ]; then
        echo "tailscaleHost must not be empty" >&2
        exit 1
      fi

      ${pkgs.tailscale}/bin/tailscale set \
        --hostname="$tailscale_host" \
        ${exitNodeFlag} \
        --advertise-exit-node=false \
        --advertise-routes= \
        --accept-routes=true \
        --accept-dns=${acceptDNS} \
        --operator=${tailscaleOperator} \
        --shields-up=false \
        --ssh=false${lib.optionalString (extraFlags != []) " ${lib.escapeShellArgs extraFlags}"}
    '';
  };
}
