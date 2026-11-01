# modules/system/postgresql.nix
#
# Author: João Borges <RageKnify@gmail.com>
# URL:    https://github.com/RageKnify/Config
#
# postgresql configuration.

{
  pkgs,
  config,
  lib,
  profiles,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkOption
    types
    mkIf
    ;
  inherit (config.networking) hostName;
  cfg = config.services.postgresql;
  backupFailServiceName = "postgresqlBackupFail";
  resticBackupServiceName = config.modules.services.backups.systemdServiceName;
in
{
  config = mkIf (cfg.ensureDatabases != [ ]) {
    services.postgresql = {
      enable = true;
      package = pkgs.postgresql_18;
    };

      environment.systemPackages = [
    (
      let
        newPostgres = pkgs.postgresql_18;
        cfg = config.services.postgresql;
      in
      pkgs.writeScriptBin "upgrade-pg-cluster" ''
        set -eux
        # XXX it's perhaps advisable to stop all services that depend on postgresql
        systemctl stop postgresql

        export NEWDATA="/var/lib/postgresql/${newPostgres.psqlSchema}"
        export NEWBIN="${newPostgres}/bin"

        export OLDDATA="${cfg.dataDir}"
        export OLDBIN="${cfg.finalPackage}/bin"

        install -d -m 0700 -o postgres -g postgres "$NEWDATA"
        cd "$NEWDATA"
        sudo -u postgres "$NEWBIN/initdb" -D "$NEWDATA" ${lib.escapeShellArgs cfg.initdbArgs}

        sudo -u postgres "$NEWBIN/pg_upgrade" \
          --old-datadir "$OLDDATA" --new-datadir "$NEWDATA" \
          --old-bindir "$OLDBIN" --new-bindir "$NEWBIN" \
          "$@"
      ''
    )];

    # Create dumps of all databases
    services.postgresqlBackup = {
      enable = true;
      compression = "zstd";
      pgdumpOptions = "";
    };

    systemd.services.postgresqlBackup = {
      onFailure = [ "${backupFailServiceName}.service" ];
      startAt = lib.mkForce [ ]; # Disable timer
      # Run this before the restic service
      wantedBy = [ "${resticBackupServiceName}.service" ];
      before = [ "${resticBackupServiceName}.service" ];
    };

    systemd.services.${backupFailServiceName} = {
      restartIfChanged = false;
      serviceConfig = {
        Type = "oneshot";
        ExecStart = pkgs.writeShellScript "postgresqlBackup-failed-mail.sh" ''
          /run/wrappers/bin/sendmail -t \
          -f '"${hostName}" <${hostName}@jborges.eu>' << MESSAGE_END
          From: "${hostName}" <${hostName}@jborges.eu>
          To: "robots" <robots@jborges.eu>
          Subject: postgresqlBackup Failed for ${hostName}
          MESSAGE_END
        '';
      };
    };

    # backup the database dump
    modules.services.backups =
      let
        dumpPath = "${config.services.postgresqlBackup.location}/all.sql.zstd";
      in
      {
        paths = [ dumpPath ];
      };

    environment.persistence."/persist".directories = [
      {
        directory = "/var/lib/postgresql";
        user = "postgresql";
        group = "postgresql";
      }
    ];
  };
}
