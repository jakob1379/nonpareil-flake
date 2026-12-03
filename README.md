# nonpareil-flake

A Nix flake for [Nonpareil](https://nonpareil.readthedocs.io). Give it the reads
from a metagenome and it tells you how much of the diversity in the sample you
have covered, and how much more sequencing you would need.

<p align="center">
  <img src=".github/assets/coverage-curves.svg" width="640"
       alt="Coverage curves for three samples. Human gut is 81% covered and reaches 95% with 8 times the data. Lake Lanier is 68% covered and needs 18 times the data. Iowa soil is 56% covered and needs 45 times the data.">
</p>

These are the three example datasets that come with Nonpareil.

## Run it

You need [Nix](https://nixos.org/download/) with flakes enabled.

```nix
nix shell github:jakob1379/nonpareil-flake
nonpareil -s reads.fastq -T kmer -f fastq -b sample
NonpareilCurves.R --pdf=sample.pdf --tsv=sample.tsv sample.npo
```

`sample.pdf` is the plot. In `sample.tsv`, `C` is your coverage now and `LRstar`
is how many bases you need to reach 95%.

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
