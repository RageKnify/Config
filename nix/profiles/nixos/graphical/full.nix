# profiles/graphical/full.nix
#
# Author: João Borges <RageKnify@gmail.com>
# URL:    https://github.com/RageKnify/Config
#
# Login manager and graphical configuration.

{
  pkgs,
  config,
  lib,
  profiles,
  ...
}:
let
  hostName = config.networking.hostName;
in
{
  imports = with profiles.nixos.graphical; [ firefox ];

  programs.niri = {
    enable = true;

    package = pkgs.niri;
  };

  services.xserver = {
    enable = true;
    xkb = {
      layout = "us,us";
      variant = ",intl";
    };
  };

  services.displayManager = {
    gdm = {
      enable = true;
    };
    sessionPackages = [
      ((pkgs.writeTextFile {
        name = "fixed-niri-gdm-session";
        destination = "/share/wayland-sessions/fixed-niri.desktop";
        text = ''
          [Desktop Entry]
          Name=Fixed Niri
          Comment=A scrollable-tiling Wayland compositor
          Exec=${config.programs.niri.package}/bin/niri-session
          Type=Application
          DesktopNames=niri
          X-GDM-SessionRegisters=true
        '';
      }).overrideAttrs(old: {
        passthru = (old.passthru or { }) // {
          providedSessions = [ "fixed-niri" ];
        };
      }))
    ];
    defaultSession = "fixed-niri";
  };

  services.redshift = {
    enable = true;
    temperature = {
      day = 4000;
      night = 2500;
    };
  };

  location = {
    provider = "manual";
    # Lisboa, Portugal
    latitude = 38.43;
    longitude = -9.8;
  };

  # Required for gtk. (copied from RiscadoA)
  services.dbus.packages = [ pkgs.dconf ];
  programs.dconf.enable = true;

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    font-awesome
    nerd-fonts.jetbrains-mono
  ];

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };
  # rtkit is optional but recommended
  security.rtkit.enable = true;

  security.pam.services.xscreensaver.enable = true;

  environment.systemPackages = with pkgs; [
    arandr
    (discord.override {
      nss = nss_latest; # hyperlinks can't open in Firefox without this
      withOpenASAR = true; # it's supposed to be better
    })
    kdePackages.dolphin
    feh
    gimp
    libdisplay-info
    libreoffice
    pavucontrol
    thunderbird
    unstable.ghidra-bin
    latest.signal-desktop
    vlc
    xcape
    xclip
    xkbcomp
    zathura
  ];

  services.gnome.gnome-keyring.enable = true;
}
