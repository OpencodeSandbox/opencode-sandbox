{
  config,
  lib,
  ...
}: {
  microvm.hypervisor = "qemu";
  microvm.mem = config.opencode-sandbox.limits.mem;
  microvm.vcpu = config.opencode-sandbox.limits.vcpu;

  microvm.forwardPorts =
    map (
      port: {
        from = "guest";
        guest.address = "10.0.2.10";
        guest.port = port;
        host.address = "127.0.0.1";
        host.port = port;
      }
    )
    config.opencode-sandbox.forwardPorts;

  microvm.interfaces = [
    {
      type = "user";
      id = "sandbox-a1";
      mac = "02:00:00:00:00:01";
    }
  ];

  microvm.shares =
    [
      {
        tag = "work";
        source = ".sandbox";
        mountPoint = "/home/user/work";
      }
    ]
    ++ lib.optional
    (config.opencode-sandbox.opencode.config.mountHomeConfig)
    {
      tag = "opencode";
      source = "${builtins.getEnv "HOME"}/.config/opencode";
      mountPoint = "/home/user/.config/opencode";
    };

  /*
  systemd creates missing mount point directories — and their parents —
  as root when a mount unit starts, so sharing the host's opencode config
  into ~/.config/opencode leaves ~/.config itself root-owned. that breaks
  every tool writing under ~/.config: chromium's crashpad database, for
  example, is pinned to ~/.config relative to the *default* user data dir
  (it ignores --user-data-dir, see crbug.com/40447560) and hard-crashes
  during startup when it cannot create its dump directory there. this rule
  re-asserts the user's ownership at boot: systemd-tmpfiles-setup runs
  after local-fs.target, which is where the fstab-generated mount units
  are pulled in, so the directory exists by then and gets fixed up.
  */
  systemd.tmpfiles.rules =
    lib.optionals
    (config.opencode-sandbox.opencode.config.mountHomeConfig)
    ["d /home/user/.config 0755 user user - -"];

  microvm.writableStoreOverlay = "/nix/.rw-store";
  microvm.volumes = [
    {
      image = config.opencode-sandbox.volume.path;
      mountPoint = config.microvm.writableStoreOverlay;
      size = config.opencode-sandbox.limits.store;
    }
  ];
}
