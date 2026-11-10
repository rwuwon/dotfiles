# https://nix.dev/tutorials/nixos/distributed-builds-setup.html
{
  users.users.remotebuild = {
    isSystemUser = true;
    group = "remotebuild";
    useDefaultShell = true;

    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIFEgyZic2e4CQf7jdPAyhV9u3UYQTrn7nyszeTp1AMN root@pi3"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAx2whgdLZHJvNCVT8EsVihVvCf6Wcb+eVGvkXW5OgA6 root@pi4"
    ];
  };

  users.groups.remotebuild = {};

  nix = {
    nrBuildUsers = 64;
    settings = {
      trusted-users = [ "remotebuild" ];

      min-free = 10 * 1024 * 1024;
      max-free = 200 * 1024 * 1024;

      max-jobs = "auto";
      cores = 0;
    };
  };

  systemd.services.nix-daemon.serviceConfig = {
    MemoryAccounting = true;
    MemoryMax = "90%";
    OOMScoreAdjust = 500;
  };
}
