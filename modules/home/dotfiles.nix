{...}: {
  home.file = {
    ".config/alacritty/alacritty.toml".source = ../../modules/home/config/alacritty/alacritty.toml;
    # Legacy hyprlang config kept for rollback; .conf support removed in Hyprland 0.57
    # ".config/hypr/hyprland.conf".source = ../../modules/home/config/hypr/hyprland.conf;
    ".config/hypr/hyprland.lua".source = ../../modules/home/config/hypr/hyprland.lua;
    ".config/hypr/hyprlock.conf".source = ../../modules/home/config/hypr/hyprlock.conf;
    ".config/hypr/hypridle.conf".source = ../../modules/home/config/hypr/hypridle.conf;
    ".config/hypr/scripts/awww-random.sh".source = ../../modules/home/config/hypr/scripts/awww-random.sh;
    ".config/feh/themes".source = ../../modules/home/config/feh/feh.conf;
    ".config/waybar/config".source = ../../modules/home/config/waybar/config;
    ".config/waybar/style.css".source = ../../modules/home/config/waybar/style.css;
    ".config/waybar/scripts/tailscale.sh".source = ../../modules/home/config/waybar/scripts/tailscale.sh;
    ".config/waybar/scripts/mullvad.sh".source = ../../modules/home/config/waybar/scripts/mullvad.sh;
    ".config/waybar/scripts/gpu.sh".source = ../../modules/home/config/waybar/scripts/gpu.sh;
    ".config/waybar/scripts/usage.sh".source = ../../modules/home/config/waybar/scripts/usage.sh;
    # cloud storage waybar module disabled
    ".config/wlogout/layout".source = ../../modules/home/config/wlogout/layout;
    ".config/wlogout/style.css".source = ../../modules/home/config/wlogout/style.css;
    ".config/wlogout/icons".source = ../../modules/home/config/wlogout/icons;
    ".config/rofi/config.rasi".source = ../../modules/home/config/rofi/config.rasi;
    ".config/rofi/theme.rasi".source = ../../modules/home/config/rofi/theme.rasi;
    ".config/dunst/dunstrc".source = ../../modules/home/config/dunst/dunstrc;
  };
}
