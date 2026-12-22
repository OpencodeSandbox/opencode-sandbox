{
  inputs.opencode-sandbox.url = "path:../../";

  outputs = {opencode-sandbox, ...}: let
    system = "x86_64-linux";
  in {
    packages.${system} = rec {
      sandbox = opencode-sandbox.packages.${system}.sandbox.override {
        opencode-sandbox = {
          git.remote.url = "https://github.com/OpencodeSandbox/opencode-sandbox.git";
          opencode.config.path = ./opencode.jsonc;
        };
      };

      default = sandbox;
    };
  };
}
