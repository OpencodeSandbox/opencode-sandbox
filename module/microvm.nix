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

  # Fixes permission rules related to mounting `.config` as a shared volume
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
