{ pkgs }:

pkgs.stdenv.mkDerivation rec {
  pname = "prismlauncher-mypkg";
  version = "9.1"; # Check the website for the latest version

  # 1. We fetch the pre-compiled generic Linux binary
  src = pkgs.fetchurl {
    url = "https://github.com/PrismLauncher/PrismLauncher/releases/download/${version}/PrismLauncher-Linux-${version}.tar.gz";
    # You get this hash by running: nix-prefetch-url <url>
    # For now, put a dummy hash, try to build, and Nix will tell you the real one.
    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };

  # 2. These tools help us patch the binary
  nativeBuildInputs = [
    pkgs.autoPatchelfHook   # The magic tool: searches for missing libs and patches the binary
    pkgs.wrapQtAppsHook     # The Qt magic: sets up QT_PLUGIN_PATH and icons
    pkgs.makeWrapper        # Allows us to add xrandr/java to PATH
  ];

  # 3. The list of libraries we discovered together
  buildInputs = with pkgs; [
    # C++ and System
    stdenv.cc.cc.lib
    zlib
    glib
    
    # Graphics
    libGL
    libglvnd
    mesa
    libdrm
    
    # X11 / Windowing
    xorg.libX11
    xorg.libXcursor
    xorg.libXext
    xorg.libXrandr
    xorg.libXxf86vm
    libxkbcommon
    
    # Audio
    openal
    alsa-lib
    pipewire
    
    # Qt6 Framework (Crucial!)
    qt6.qtbase
    qt6.qt5compat
    qt6.qtnetworkauth
    qt6.qtsvg
    qt6.qtwayland
  ];

  # 4. Installation Script
  installPhase = ''
    runHook preInstall

    # Create the output directory
    mkdir -p $out/bin
    
    # Copy the binary from the source tarball to the output
    cp bin/PrismLauncher $out/bin/prismlauncher-mypkg

    # We need to manually fix permissions usually
    chmod +x $out/bin/prismlauncher-mypkg

    runHook postInstall
  '';

  # 5. Post-fixup: This runs AFTER autoPatchelf.
  # We need to ensure xrandr and Java are found in the PATH.
  postFixup = ''
    wrapProgram $out/bin/prismlauncher-mypkg \
      --prefix PATH : ${pkgs.lib.makeBinPath [ pkgs.xorg.xrandr pkgs.jdk17 ]}
  '';
}
