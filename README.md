 <h1 id="header" align="center">
  <img src="https://github.com/NixOS/nixos-artwork/blob/c68a508b95baa0fcd99117f2da2a0f66eb208bbf/logo/nix-snowflake-colours.svg" width="96px" height="96px" />
  <br>
  sysBOFH
</h1>

<h2 align="center">BOFH NixOS Configuration</h2>

<div align="center">

[![NixOS](https://img.shields.io/badge/NixOS-Configuration-blue)](https://nixos.org)
[![NixOS Unstable](https://img.shields.io/badge/NixOS-unstable-blue.svg?style=flat-square&logo=NixOS&logoColor=white)](https://nixos.org)
[![aarch64](https://img.shields.io/badge/arch-aarch64-blue)](hosts/hydra)
[![hyprland](https://img.shields.io/badge/hyprland-unstable-informational.svg?style=flat&logo=wayland)](https://hypr.land/)

</div>

## Index

- [About](#About)
- [Structure](#Structure)
- [N1X](#N1X)
- [Usage](#Usage)
- [NixVim](#NixVim)
- [License](#License)

## About

### sysBOFH Project

This is the NixOS configuration for my personal computer, currently:  
**ASUS ProArt P14** on the [NVIDIA RTX Spark N1X](https://www.nvidia.com/en-us/products/rtx-spark/specifications/) platform (aarch64)

<table>
  <tr><td>CPU</td><td>NVIDIA N1X, 20 Arm cores: 10 Cortex-X925 (up to 4.0 GHz) and 10 Cortex-A725 (up to 2.8 GHz)</td></tr>
  <tr><td>GPU</td><td>NVIDIA RTX Spark N1X, 6144-core Blackwell RTX</td></tr>
  <tr><td>Memory</td><td>128 GB unified memory</td></tr>
  <tr><td>Storage</td><td>4 TB (NVMe)</td></tr>
</table>

### High level overview

- [SDDM](https://github.com/sddm/sddm) login manager
- [Wayland](https://wayland.freedesktop.org/) with [Hyprland](https://hypr.land/) and
  [waybar](https://github.com/alexays/waybar)
- [Ghostty](https://ghostty.org/) terminal, tmux and [starship](https://starship.rs/) prompt
- [SOPS-Nix](https://github.com/Mic92/sops-nix) for secrets
- Linux 7.3 with platform patches for the NVIDIA N1X

## Structure

```
sysbofh/
├── flake.nix
├── hosts
│   └── hydra
│       └── n1x
├── modules
│   ├── home
│   │   └── config
│   └── nixos
└── overlays
```

- [hosts/hydra](hosts/hydra) The machine: `configuration.nix`, `home.nix` and its hardware
  - [n1x](hosts/hydra/n1x) Kernel, GPU, audio, input and power support for the platform
- [modules/nixos](modules/nixos) System-wide modules
- [modules/home](modules/home) home-manager modules
  - [config](modules/home/config) Dotfiles, themes and scripts
- [overlays](overlays) Nixpkgs overlays

## N1X

Hardware support for the [NVIDIA RTX Spark N1X](https://www.nvidia.com/en-us/products/rtx-spark/specifications/) platform (20 Arm cores and a Blackwell RTX GPU
in one chip) lives in [hosts/hydra/n1x](hosts/hydra/n1x): kernel patches, NVIDIA driver patches,
audio and power settings.

- Built and tested on **ASUS ProArt P14 H7407BA**

<p align="center">
  <img src="screenshots/hydra-spark.png" alt="hydra" />
</p>

## Usage

This configuration is tied to my hardware and workflow, so I wouldn't recommend installing it _as is_ on another computer.  
Take it as a reference and copy the modules you find useful.

```bash
sudo nixos-rebuild switch --flake .#hydra
home-manager switch --flake .#bofh@hydra
```

## NixVim

My BOFH [NixVim](https://nix-community.github.io/nixvim/) distro

https://github.com/wverac/nixvim

```nix
nix run github:wverac/nixvim
```

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
