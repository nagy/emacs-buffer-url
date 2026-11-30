{
  description = "Copy or browse the URL of the current Emacs buffer (Emacs package)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      # One nixpkgs closure, no duplicates.
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # The house Emacs package build, ERT run, lint gate and formatter.
    common.url = "github:nagy/common";
  };

  outputs =
    inputs@{
      flake-parts,
      treefmt-nix,
      common,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        treefmt-nix.flakeModule
        common.flakeModules.treefmt
        common.flakeModules.emacs
      ];

      systems = [ "x86_64-linux" ];

      perSystem =
        { pkgs, ... }:
        {
          # Name, version, description, licence, homepage and maintainers come
          # from the header of buffer-url.el.
          nagy.emacs = {
            enable = true;
            src = ./.;
            name = "buffer-url";

            # One ERT test initializes a throwaway repository, so the suite needs
            # the git CLI. A check input reaches `checkPhase' only: the installed
            # package never names git.
            checkInputs = [ pkgs.git ];

            # Both providers are optional and called through `declare-function',
            # so they belong in the shell, not in `Package-Requires'.
            devShell.extraPackages = [
              pkgs.emacsPackages.magit
              pkgs.emacsPackages.browse-at-remote
            ];
          };
        };
    };
}
