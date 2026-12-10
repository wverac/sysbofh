{
  inputs,
  pkgs,
  ...
}: {
  environment.systemPackages = with pkgs; [
    nix-index
    inxi
    yazi
    ncdu
    ueberzugpp # alacritty support for yazi
    libxau # dependency of ueberzugpp
    libinput
    libinput-gestures
    tree
    killall
    ethtool
    pciutils
    usbutils
    which
    nmap
    gnupg
    dnsutils
    gotop
    iperf3
    openvpn
    mtr
    lm_sensors
    btop
    p7zip
    autossh
    alejandra # nix code formatter
    shellcheck
    nix-bash-completions
    bash-completion
    coreutils
    wireguard-tools
    nftables
    iptables
    iproute2
    # Lab
    file
    terraform
    cdrtools
    ansible
    awscli2
    # libguestfs-with-appliance
    exfatprogs
    sshuttle
    bc
    sharutils
    lazygit
    gh
    hugo
    dart-sass
    cloudflared
    ripgrep
    rclone
    # python313Packages.clustershell
    jq
    # LLM tools
    inputs.claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.codex-cli-nix.packages.${pkgs.stdenv.hostPlatform.system}.default
    pi-coding-agent
    opencode
    bun
    psmisc
    minicom
    dnsmasq
    screen
    tcpdump
    picocom
    ipmitool
    sshpass
    figlet
    parted
    dosfstools
    _1password-cli
    wtype
  ];
}
