{
  description = "sigmas system setup";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-24.11-darwin";
    home-manager.url = "github:nix-community/home-manager/release-24.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    darwin.url = "github:lnl7/nix-darwin";
    darwin.inputs.nixpkgs.follows = "nixpkgs";  
  };
  outputs = inputs: {
    darwinConfigurations.Aidens-MacBook-Air = inputs.darwin.lib.darwinSystem {
      system = "aarch64-darwin";
      pkgs = import inputs.nixpkgs {
        system = "aarch64-darwin";
      };
      modules = [
        ({pkgs, ...}: {
          programs.zsh.enable = true;
          environment.shells = [ pkgs.zsh ];
          environment.loginShell = [ pkgs.zsh ];
          nix.extraOptions = ''
            experimental-features = nix-command flakes
          '';
          system.defaults.NSGlobalDomain."com.apple.swipescrolldirection" = false;
          system.keyboard.enableKeyMapping = true;
          system.keyboard.remapCapsLockToEscape = true;
          system.stateVersion = 4;
          services.nix-daemon.enable = true;
          users.users.aiden.home = "/Users/aiden";
        })
        inputs.home-manager.darwinModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            users.aiden.imports = [
              ({pkgs, ...}: {
                home.stateVersion = "24.11";
                home.packages = [
                  pkgs.nodejs_20
                ];
		            programs.zsh.enable = true;
                programs.kitty.enable = true;
                programs.kitty.font.size = 16;
                programs.kitty.font.name = "menlo";
                programs.git.enable = true;
                programs.git.userName = "aidenmpawlowski";
                programs.git.userEmail = "aiden.m.pawlowski@gmail.com";
                programs.gitui.enable = true;
                programs.helix.enable = true;
                programs.helix.defaultEditor = true;
              })
            ];
          };
        }
      ];
    };
  };
}
