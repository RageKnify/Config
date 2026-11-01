# profiles/home/gtk.nix
#
# Author: João Borges <RageKnify@gmail.com>
# URL:    https://github.com/RageKnify/Config
#
# gtk configuration

{ pkgs, config, ... }:
{
  gtk = {
    enable = true;
    gtk4.theme = config.gtk.theme;
    font = {
      name = "Noto";
      size = 14;
    };
    iconTheme = {
      package = pkgs.papirus-icon-theme;
      name = "Papirus-Dark";
    };
    theme = {
      package = pkgs.solarc-gtk-theme;
      name = "SolArc";
    };
  };
}
