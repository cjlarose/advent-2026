{
  description = "Solutions to Advent of Code 2026";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (pkgs:
        let
          # Must match the compiler of the snapshot in stack.yaml
          haskellPackages = pkgs.haskell.packages.ghc9103;
        in
        {
          default = pkgs.mkShell {
            packages = [
              haskellPackages.ghc
              haskellPackages.haskell-language-server
              pkgs.stack
              pkgs.curl
            ];
          };
        });
    };
}
