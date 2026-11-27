{
  description = "sigmas system setup";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-24.11-darwin";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    home-manager.url = "github:nix-community/home-manager/release-24.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    darwin.url = "github:lnl7/nix-darwin";
    darwin.inputs.nixpkgs.follows = "nixpkgs";
    # adds home manager apps to mac spotlight search
    mac-app-util = {
      url = "github:hraban/mac-app-util";
      # needs SBCL >= 2.6.8 on macOS 27 (older fails: "failed to allocate ... at 0x300100000")
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };
  outputs = inputs: {
    darwinConfigurations.Aidens-MacBook-Air = inputs.darwin.lib.darwinSystem {
      system = "aarch64-darwin";
      pkgs = import inputs.nixpkgs {
        system = "aarch64-darwin";
      };
      modules = [
        inputs.mac-app-util.darwinModules.default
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
              inputs.mac-app-util.homeManagerModules.default
              ({pkgs, ...}: {
                home.stateVersion = "24.11";
                home.packages = [
                  pkgs.nodejs_20
                  pkgs.python312
                  pkgs.python312Packages.python-lsp-server
                  pkgs.uv
                ];
                programs.ruff.enable = true;
                programs.ruff.settings = {
                  line-length = 100;
                };
		            programs.zsh.enable = true;
                programs.kitty.enable = true;
                programs.kitty.font.size = 16;
                programs.kitty.font.name = "menlo";
                programs.kitty.keybindings = {
                  # launch new pane with current directory
                  "kitty_mod+enter" = "launch --cwd=current";
                };
                programs.git.enable = true;
                programs.git.userName = "aidenmpawlowski";
                programs.git.userEmail = "aiden.m.pawlowski@gmail.com";
                programs.gitui.enable = true;
                programs.helix.enable = true;
                programs.helix.defaultEditor = true;
                programs.helix.settings = {
                  editor = {
                    auto-pairs = false;
                    mouse = false;
                  };
                };
                programs.helix.languages = {
                  language-server.ruff = {
                    command = "ruff";
                    args = [ "server" ];
                  };
                  language = [
                    {
                      name = "python";
                      auto-format = true;
                      language-servers = [
                        "ruff"
                        "pylsp"
                      ];
                    }
                  ];
                };
                programs.zoxide.enable = true;
                programs.zoxide.enableZshIntegration = true;
              })
            ];
          };
        }
      ];
    };
  };
}
