{
  config,
  lib,
  pkgs,
  ...
}: {
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "bofh";
  home.homeDirectory = "/home/bofh";

  home.stateVersion = "25.05"; # Please read the comment before changing.

  imports = [
    ../../modules/home/mimedefault.nix
    ../../modules/home/gtktheme.nix
    ../../modules/home/dotfiles.nix
    ../../modules/home/avizo.nix
    ../../modules/home/vim.nix
    ../../modules/home/tmux.nix
    ../../modules/home/herdr.nix
    ../../modules/home/bofhbash.nix
    ../../modules/home/fastfetch.nix
    ../../modules/home/ghostty.nix
  ];

  # Disable mismatched versions warning
  home.enableNixpkgsReleaseCheck = false;

  # dotfiles
  home.file = {
    ".config/scripts/exitnode.sh".source = ../../modules/home/config/scripts/exitnode.sh;
  };

  # VPN prompt indicator
  programs.starship.settings.custom = {
    vpn_script.command = lib.mkForce "${config.home.homeDirectory}/.config/scripts/exitnode.sh";
    tailscale_script.disabled = true;
  };

  # Packages that should be installed to the user profile.
  home.packages = [
  ];

  home.sessionVariables = {
    TERM = "xterm-256color";
  };

  # Overlays
  nixpkgs = {
    overlays = [
      (import ../../overlays/tokyo-night-gruvbox.nix)
    ];
    config = {
      allowUnfree = true;
    };
  };

  # Basic configuration of git
  programs.git = {
    enable = true;
    settings = {
      user.name = "William Vera";
      user.email = "wv@linux.com";
      init.defaultBranch = "main";
    };
  };

  # restart services on change
  systemd.user.startServices = "sd-switch";

  # notifications about home-manager news
  news.display = "silent";

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # Present frames from CPU memory
  programs.ghostty.package = pkgs.ghostty.overrideAttrs (old: {
    postPatch =
      (old.postPatch or "")
      + ''

        substituteInPlace src/renderer/OpenGL.zig \
          --replace-fail "if (presentation_health == .healthy) {" \
                         "if (presentation_health == .healthy and false) {"
      '';
  });
}
