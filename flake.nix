{
  description = "Python + Pygame + VSCode + Tabby dev environment";

  inputs = {
    nixos-config.url = "github:BerndDonner/NixOS-Config";
    nixpkgs.follows = "nixos-config/nixpkgs";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixos-config,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [
          nixos-config.overlays.unstable
        ];
      };

      pythonDev = nixos-config.lib.mkPythonDevShell;
    in
    {
      apps.${system}.smoke-test = nixos-config.lib.mkSmokeTest {
        inherit pkgs;
        command = [
          "bash"
          "-ec"
          ''
            python -c 'import debugpy, pygame; surface = pygame.Surface((8, 8)); surface.fill((10, 20, 30)); assert surface.get_at((0, 0))[:3] == (10, 20, 30); print(pygame.version.ver)'
            black --version
            isort --version
            code --version
          ''
        ];
      };

      devShells.${system}.default = pythonDev {
        inherit pkgs;
        inputs = { inherit nixos-config nixpkgs; };
        checkInputs = [ "nixos-config" ];
        flakeLockPath = ./flake.lock; # 🔹 absolute path from the project’s perspective
        symbol = "🐍";
        pythonVersion = pkgs.python3;

        pythonPackages = ps: [
          ps.pygame-ce
          ps.debugpy
        ];
        pythonTools = ps: [
          ps.black
          ps.isort
        ];
        extraPackages = [ pkgs.vscode ];

        message = "🐍 VSCode + Tabby + Python development shell ready";
      };
    };
}
