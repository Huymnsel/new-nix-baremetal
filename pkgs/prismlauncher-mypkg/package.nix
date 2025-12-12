# pkgs/prismlauncher-mypkg/package.nix
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  
  # Runtime dependencies (what we discovered!)
  kdePackages,
  glfw3-minecraft,
  openal,
  alsa-lib,
  libjack2,
  libpulseaudio,
  pipewire,
  libGL,
  xorg,
  udev,
  vulkan-loader,
  flite,
  gamemode,
  libusb1,
}:

stdenv.mkDerivation rec {
  pname = "prismlauncher-mypkg";
  version = "9.4";

  src = fetchurl {
    url = "https://github.com/PrismLauncher/PrismLauncher/releases/download/${version}/PrismLauncher-Linux-${version}.tar.gz";
    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";  # Update this!
  };

  nativeBuildInputs = [
    autoPatchelfHook    # Automatically patches ELF binaries
    makeWrapper
  ];

  buildInputs = [
    kdePackages.qtbase
    kdePackages.qtsvg
    kdePackages.qtwayland
    kdePackages.qtnetworkauth
    
    stdenv.cc.cc.lib
    glfw3-minecraft
    openal
    alsa-lib
    libjack2
    libpulseaudio
    pipewire
    libGL
    xorg.libX11
    xorg.libXcursor
    xorg.libXext
    xorg.libXrandr
    xorg.libXxf86vm
    udev
    vulkan-loader
    flite
    gamemode
    libusb1
  ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    
    mkdir -p $out/bin $out/share
    cp -r . $out/share/prismlauncher
    
    makeWrapper $out/share/prismlauncher/bin/PrismLauncher $out/bin/prismlauncher
    
    runHook postInstall
  '';

  meta = with lib; {
    description = "My custom Prism Launcher package";
    homepage = "https://prismlauncher.org/";
    license = licenses.gpl3Only;
    platforms = platforms.linux;
    mainProgram = "prismlauncher";
  };
}
