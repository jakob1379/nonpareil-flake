{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  rPackages,
  rWrapper,
  versionCheckHook,
  zlib,
}:

let
  r = rWrapper.override {
    packages = with rPackages; [
      Nonpareil
      optparse
      jsonlite
    ];
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "nonpareil";
  version = "3.5.5";

  src = fetchFromGitHub {
    owner = "lmrodriguezr";
    repo = "nonpareil";
    tag = "v${finalAttrs.version}";
    hash = "sha256-jZN7VgQLgmDW+N9kcyePvXYGUQL1goFvdMWBsuOVrSI=";
  };

  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [ zlib ];

  makeFlags = [
    "prefix=$(out)"
    "cpp=${stdenv.cc.targetPrefix}c++"
    "R=true"
  ];
  buildFlags = [ "nonpareil" ];

  postPatch = "patchShebangs test.bash";
  doCheck = true;

  postInstall = ''
    install -Dm644 utils/NonpareilCurves.R -t $out/share/nonpareil
    makeWrapper ${r}/bin/Rscript $out/bin/NonpareilCurves.R \
      --add-flags $out/share/nonpareil/NonpareilCurves.R
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-V";
  doInstallCheck = true;
  postInstallCheck = "$out/bin/NonpareilCurves.R --help > /dev/null";

  meta = {
    description = "Estimate metagenomic coverage and sequence diversity";
    homepage = "https://nonpareil.readthedocs.io";
    license = lib.licenses.artistic2;
    mainProgram = "nonpareil";
    platforms = lib.platforms.unix;
  };
})
