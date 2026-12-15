{
  fetchFromGitHub,
  kernel,
  kernelModuleMakeFlags,
  stdenv,
}:
stdenv.mkDerivation {
  __structuredAttrs = true;
  installPhase = ''
    runHook preInstall
    make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build M="$PWD" \
      "''${makeFlags[@]}" INSTALL_MOD_PATH="$out" modules_install
    runHook postInstall
  '';
  makeFlags = kernelModuleMakeFlags ++ [
    "KERNEL_DIR=${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
  ];

  nativeBuildInputs = kernel.moduleBuildDependencies;

  pname = "tcp-brutal";
  src = fetchFromGitHub {
    hash = "sha256-bTONQmOOt5EICvR3lHRo3YhiGIFKX7dOV+8qtr5r+lI=";
    owner = "apernet";
    repo = "tcp-brutal";
    rev = "d2397ff8bca04a29fd2de01cf7d2d4b825224de8";
  };
  version = "2.0.1";
}
