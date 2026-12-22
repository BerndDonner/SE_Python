{
  description = "Python + Pygame + VSCode + Tabby dev environment";

  inputs = {
    nixos-config.url = "github:BerndDonner/NixOS-Config";
    nixpkgs.follows = "nixos-config/nixpkgs";
  };

  outputs = { self, nixpkgs, nixos-config, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [
          nixos-config.overlays.unstable
          nixos-config.overlays.pygame-avx2
        ];
      };

      pythonDev = nixos-config.lib.mkPythonDevShell;
    in
    {
      apps.${system}.smoke-test = nixos-config.lib.mkSmokeTest {
        inherit pkgs;
        command = [ "bash" "-ec" ''
          python -c 'import debugpy, pygame; surface = pygame.Surface((8, 8)); surface.fill((10, 20, 30)); assert surface.get_at((0, 0))[:3] == (10, 20, 30); print(pygame.version.ver)'
          black --version
          isort --version
        '' ];
      };

      devShells.${system}.default = pythonDev {
        inherit pkgs;
        inputs = { inherit nixos-config nixpkgs; };
        checkInputs = [ "nixos-config" ];
        flakeLockPath = ./flake.lock;   # 🔹 absolute path from the project’s perspective
        symbol = "🐍";
        pythonVersion = pkgs.python3;

        extraPackages = with pkgs; [
          python3Packages.pygame-avx2
          python3Packages.debugpy
          python3Packages.black
          python3Packages.isort
          vscode-fhs                       # proprietäre VSCode-Version
        ];

        message = "🐍 VSCode + Tabby + Python development shell ready";
      };
    };
}
