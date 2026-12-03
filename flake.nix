{
  description = "Nix flake for Nonpareil: metagenome coverage estimation and projection";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    utils.url = "github:numtide/flake-utils";
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      utils,
      git-hooks,
      ...
    }:
    {
      overlays.default = final: _: {
        nonpareil = final.callPackage ./package.nix { };
      };
    }
    // utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        nonpareil = pkgs.callPackage ./package.nix { };

        pre-commit = git-hooks.lib.${system}.run {
          src = ./.;
          hooks = {
            check-added-large-files.enable = true;
            check-case-conflicts.enable = true;
            check-merge-conflicts.enable = true;
            check-symlinks.enable = true;
            check-yaml.enable = true;
            detect-private-keys.enable = true;
            end-of-file-fixer.enable = true;
            fix-byte-order-marker.enable = true;
            mixed-line-endings = {
              enable = true;
              args = [ "--fix=auto" ];
            };
            trim-trailing-whitespace.enable = true;

            nixfmt.enable = true;
            deadnix.enable = true;
            statix.enable = true;
            flake-checker.enable = true;

            prettier = {
              enable = true;
              args = [ "--prose-wrap=always" ];
              types_or = [
                "markdown"
                "json"
              ];
            };

            codespell = {
              enable = true;
              name = "codespell";
              entry = "${pkgs.codespell}/bin/codespell --write-changes";
              types = [ "text" ];
              excludes = [ "^flake\\.lock$" ];
            };

            yamlfix = {
              enable = true;
              name = "yamlfix";
              entry = "${pkgs.coreutils}/bin/env YAMLFIX_LINE_LENGTH=120 ${pkgs.yamlfix}/bin/yamlfix";
              types = [ "yaml" ];
            };

            betterleaks = {
              enable = true;
              name = "betterleaks";
              entry = "${pkgs.betterleaks}/bin/betterleaks git --pre-commit --redact --staged --verbose";
              pass_filenames = false;
            };

            check-github-workflows = {
              enable = true;
              name = "check-github-workflows";
              entry = "${pkgs.check-jsonschema}/bin/check-jsonschema --builtin-schema vendor.github-workflows";
              files = "^\\.github/workflows/.*\\.ya?ml$";
            };
            check-dependabot = {
              enable = true;
              name = "check-dependabot";
              entry = "${pkgs.check-jsonschema}/bin/check-jsonschema --builtin-schema vendor.dependabot";
              files = "^\\.github/dependabot\\.ya?ml$";
            };

            zizmor.enable = true;
            actionlint.enable = true;
          };
        };
      in
      {
        packages = {
          inherit nonpareil;
          default = nonpareil;
        };

        checks = {
          inherit pre-commit nonpareil;
        };

        formatter = pkgs.nixfmt;

        devShells.default = pkgs.mkShell {
          inputsFrom = [ nonpareil ];
          buildInputs = pre-commit.enabledPackages;
          inherit (pre-commit) shellHook;
        };
      }
    );
}
