# profiles/home/ssh.nix
#
# Author: João Borges <RageKnify@gmail.com>
# URL:    https://github.com/RageKnify/Config
#
# ssh configuration

{ config, lib, ... }:
{
  programs.ssh = {
    enable = true;

    enableDefaultConfig = false;

    settings = {
      "*" = {
        ForwardAgent = false;
        AddKeysToAgent = "yes";
        IdentityFile = "~/.ssh/id_ed25519";
        Compression = false;
        ServerAliveInterval = 0;
        ServerAliveCountMax = 3;
        HashKnownHosts = false;
        UserKnownHostsFile = "~/.ssh/known_hosts";
        ControlMaster = "no";
        ControlPath = "~/.ssh/master-%r@%n:%p";
        ControlPersist = "no";
        SetEnv = {
          TERM = "xterm-256color";
        };
      };
      azazel = {
        hostname = "v2202306202437232333.happysrv.de";
      };
      b-azazel = {
        user = "root";
        hostname = "v2202306202437232333.happysrv.de";
        port = 2222;
      };
      conquest = {
        hostname = "conquest.bible.jborges.eu";
      };
      sig = {
        hostname = "sigma03.tecnico.ulisboa.pt";
        user = "ist189482";
      };
      nex = {
        hostname = "nexus1.rnl.tecnico.ulisboa.pt";
        user = "ist189482";
      };
      clu = {
        hostname = "cluster.rnl.tecnico.ulisboa.pt";
        user = "ist189482";
      };
      re2 = {
        user = "root";
        hostname = "10.11.99.1";
      };
    };
  };
}
