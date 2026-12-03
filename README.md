# nonpareil-flake

Nix flake for [Nonpareil](https://github.com/lmrodriguezr/nonpareil), which
estimates how much of a metagenome your sequencing has covered.

```sh
nix run github:jakob1379/nonpareil-flake -- -s reads.fastq -T kmer -f fastq -b output
```

## Use it in a devshell

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nonpareil.url = "github:jakob1379/nonpareil-flake";
    nonpareil.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    { nixpkgs, nonpareil, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = [ nonpareil.packages.${system}.default ];
      };
    };
}
```
