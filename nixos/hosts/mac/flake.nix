# flake.nix skeleton:

{
  description = "MacOS Flake";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    darwin.inputs.nixpkgs.follows = "nixpkgs";
    television.url = "github:alexpasmantier/television";
  };

  outputs = { self, nixpkgs, darwin, television }: {
    packages."aarch64-darwin".default =
      # let pkgs = nixpkgs.legacyPackages."aarch64-darwin";
      let
        pkgs = import nixpkgs {
          system = "aarch64-darwin";
          config.allowUnfree = true;
          config.problems.handlers = {
            "fzf.fish".broken = "ignore";
          };
          overlays = [
            (final: prev: {
              llama-cpp = prev.llama-cpp.overrideAttrs (oldAttrs: {
                doCheck = false;
              });
            })
          ];
        };
      in pkgs.buildEnv {
        name = "home-packages";
        pathsToLink = [ "/bin" "/share" "/lib" ];
        paths =
          (import ../../modules/shared-packages.nix { inherit pkgs; })
          ++ (import ../../modules/darwin-packages.nix { inherit pkgs; })
          ++ [ television.packages."aarch64-darwin".default ];
      };
  };

  # prograns.fish.enable = true;
  # programs.java.enable = true;
}
