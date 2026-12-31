# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, inputs, /*pkgs-stable, */... }:

# let
#   pkgs-stable = import inputs.nixpkgs2505 {
#     system = pkgs.stdenv.hostPlatform.system;
#     # config.allowUnfree = true;
#   };
# in
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./nix-ld.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  system.nixos.label = "add_obsidian_now_wow-not_use_niri_or_noctalia_enable_anymore-add_victor-mono_font";

  # boot.loader.grub = {
  #   enable = true;
  #   device = "nodev";
  #   efiSupport = true;
  #   efiInstallAsRemovable = true;
  # };

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.supportedFilesystems = [ "ntfs" ];
  boot.extraModprobeConfig = ''
    options snd-intel-dspcfg dsp_driver=1
    options snd_hda_intel power_save=1
  '';

  networking.hostName = "anewlaptop"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager = {
    enable = true;
    # dns = "none";
    insertNameservers = [ "1.1.1.1" "8.8.8.8" ];
  };
  networking.nameservers = [ "1.1.1.1" "8.8.8.8" ];

  # Set your time zone.
  time.timeZone = "Asia/Ho_Chi_Minh";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocales = "all";
  
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "vi_VN";
    LC_IDENTIFICATION = "vi_VN";
    LC_MEASUREMENT = "vi_VN";
    LC_MONETARY = "vi_VN";
    LC_NAME = "vi_VN";
    LC_NUMERIC = "vi_VN";
    LC_PAPER = "vi_VN";
    LC_TELEPHONE = "vi_VN";
    LC_TIME = "vi_VN";
  };

  i18n.inputMethod = {
    type = "fcitx5";
    enable = true;
    fcitx5 = {
      waylandFrontend = true;
      addons = with pkgs; [
        kdePackages.fcitx5-qt
        fcitx5-bamboo
      ];
    };
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  # services.displayManager.sddm.enable = true;
  services.displayManager.sddm = {
    enable = true;
    extraPackages = with pkgs; [
      kdePackages.qtvirtualkeyboard
    ];
  };
  services.displayManager.defaultSession = "plasma";
  services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
  services.xserver.videoDrivers = [ "modesetting" ];

  services.tailscale.enable = true;

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Do not write journald logs to disk
  # https://news.ycombinator.com/item?id=49290215
  services.journald.settings.Journal = {
    Storage = "volatile";
    MaxRetentionSec = "1day";
  };

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;

    # wireplumber.extraConfig."10-no-ucm" = {
    #   "monitor.alsa.properties" = {
    #     "alsa.use-ucm" = false;
    #   };
    # };

    wireplumber.extraConfig = {
      "10-builtin-no-ucm" = {
        "monitor.alsa.rules" = [
          {
            matches = [
              { "device.name" = "~alsa_card.pci-*"; }
            ];
            actions = {
              update-props = {
                "api.alsa.use-ucm" = false;
              };
            };
          }
        ];
      };

      "11-usb-audio" = {
        "monitor.alsa.rules" = [
          {
            matches = [
              { "device.name" = "~alsa_card.usb-*"; }
            ];
            actions = {
              update-props = {
                "api.alsa.use-ucm" = true;
                "api.alsa.use-acp" = true;
              };
            };
          }
        ];
      };
    };

    # extraConfig.pipewire = {
    #   "10-set-quantums" = {
    #     "context.properties" = {
    #       "default.clock.quantum" = 2048;
    #       "default.clock.min-quantum" = 1024;
    #       "default.clock.max-quantum" = 4096;
    #     };
    #   };
    # };
    # If you want to use JACK applications, uncomment this
    # jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    # media-session.enable = true;
  };

    # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;
  services.flatpak.enable = true;
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
  services.thermald.enable = true;
  systemd.services.flatpak-repo = {
    wantedBy = [ "multi-user.target" ];

    path = [ pkgs.flatpak ];
    script = ''
      flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
    '';
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.qhuy = {
    isNormalUser = true;
    description = "Quang Huy";
    extraGroups = [ "podman" "docker" "networkmanager" "wheel" "input" "dialout" "wireshark" ];
    packages = with pkgs; [
      kdePackages.kate
      # thunderbird
    ];
  };

  # Install firefox.
  programs.firefox.enable = true;
  programs.chromium.enable = true;
  # programs.waybar.enable = true;
  # programs.niri.enable = true;
  programs.mango.enable = true;

  programs.wireshark.enable = true;

  programs.starship = {
    enable = true;
    presets = [ "nerd-font-symbols" ];
  };
  programs.appimage = {
    enable = true;
    binfmt = true;
  };
  programs.nh = {
    enable = true;
    flake = "/home/qhuy/nixos-dotfiles";
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # virtualisation.docker.enable = true;
  virtualisation.podman = {
    enable = true;
    # dockerCompat = true;
    defaultNetwork.settings = { dns_enabled = true; };
    dockerSocket.enable = true;
  };
  virtualisation.containers.registries = {
    settings = {
      unqualified-search-registries = [ "docker.io" "quay.io" "ghcr.io" ];
    };
    # insecure = [ "localhost:5000" ]; # Uncomment when want to run something like `podman pull localhost:5000/myimage:latest`
  };

  xdg.portal = {
    enable = true;
    wlr.enable = false; # on KDE should disable
    xdgOpenUsePortal = true;

    extraPortals = [ pkgs.xdg-desktop-portal-gtk pkgs.kdePackages.xdg-desktop-portal-kde pkgs.xdg-desktop-portal-gnome ];

    config = {
      common.default = [ "gtk" ];
      kde.default = [ "kde" ];
      niri.default = [ "gnome" "gtk"  ];
      niri."org.freedesktop.impl.portal.ScreenCast" = [ "gnome" ];
      niri."org.freedesktop.impl.portal.Screenshot" = [ "gnome" ];
    };
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
  # EDITORS
    vim
    neovim
  # CLI UTILITIES
    wget
    git
    bat
    ripgrep
    fd
    eza
    docker-compose
    podman-compose
    yt-dlp
    aria2
    fastfetch
    magic-wormhole
    tailscale
    postgresql
    pgadmin4-desktopmode
    # cloudflared
  # TUI UTILITIES
    yazi
    lazygit
    zellij
    btop
    duf
    gdu
    ncdu
    erdtree
    podman-tui
    ov # better `less`
  # GUI UTILITIES
    gparted
    ibus-engines.bamboo
    alacritty
    xwayland-satellite
    pomodoro-gtk
    mpv
    feh
    # swaynotificationcenter
    pcmanfm
    meld
    obsidian
    bottles
    qbittorrent
    wireshark
    syncthing
    # hexchat
    # librewolf-bin error: Package ‘librewolf-bin-143.0.4-1’ in /nix/store/llpp2pmwcm81h1j45bw4mz9ifxgfxmzj-source/pkgs/applications/networking/browsers/firefox/wrapper.nix:565 is marked as insecure, refusing to evaluate.
    # microsoft-edge
    chromium
    libreoffice-qt
    hunspell
    hunspellDicts.en_US
    # eclipses.eclipse-java
    # scenebuilder
    # gitg
    # # LUTRIS =======================================================================
    # (lutris.override {
    #   extraLibraries = pkgs: with pkgs; [
    #     libtheora
    #   ];
    #   extraPkgs = pkgs: with pkgs; [
    #     # List library dependencies here
    #     libgudev
    #     libvdpau
    #     speex
    #
    #     libogg
    #     libvorbis
    #     opusfile
    #     glib
    #     xz          # For liblzma
    #     freetype
    #     dbus
    #     gtk3
    #     pango
    #     cairo
    #     gdk-pixbuf
    #     # pkgs.libsoup_2_4
    #
    #     # GStreamer libs (fixes your specific warnings)
    #     gst_all_1.gstreamer
    #     gst_all_1.gst-plugins-base
    #     gst_all_1.gst-plugins-good
    #     gst_all_1.gst-plugins-bad
    #     gst_all_1.gst-plugins-ugly
    #     gst_all_1.gst-libav
    #   ];
    # })
# ------------------------------------------------------------------------------
  # RICING
    waybar
    noctalia
    fuzzel
    wlogout
    swaylock
    brightnessctl
    pavucontrol
    # blueberry
    # blueman
    fzf
    rofi
    libnotify
    swaybg
  # COMPOSITORS STUFF
    xdotool
    wev
    eww
    wl-clipboard
    xclip
  # THEMING STUFF
    gtk3
    papirus-icon-theme
    kdePackages.oxygen
    adwaita-icon-theme
    bibata-cursors
    libsForQt5.qtstyleplugin-kvantum
    qt6Packages.qtstyleplugin-kvantum
  # DEV STUFF
    # nodejs
    zed-editor
    typst
    tinymist
    gawk
    # temurin-jre-bin
    gcc
    gdb
    python3
    # pkgs-stable.clang-tools
    # pkgs-stable.clang
    inputs.nixpkgs2505.legacyPackages.${pkgs.stdenv.hostPlatform.system}.clang-tools
    inputs.nixpkgs2505.legacyPackages.${pkgs.stdenv.hostPlatform.system}.clang

    lua-language-server
    stylua
    emacs
  # SYSTEM STUFF
    powertop
    linuxPackages.turbostat
    acpica-tools
    xxd
    bc
    libva-utils
    nwg-look
    easyeffects
    nvtopPackages.intel
    intel-gpu-tools
    proton-vpn
    distrobox
    # boxbuddy # distrobox GUI
    cliphist
    croc
    zenity
    # kdePackages.kdialog
    junction
    wineWow64Packages.stableFull
    # wineWowPackages.waylandFull
    winetricks
    # gnumake
    # yarn
    steam-run
    unzip
    unrar

    onboard
    # xorg.xrandr
    # pciutils
    # mesa-demos
    # inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    EDITOR = "nvim";
    LIBVA_DRIVER_NAME = "iHD";
    QS_ICON_THEME = "Papirus-Light";
    MANPAGER = "nvim +Man!";
    HISTCONTROL = "erasedups";
    HISTSIZE = "1000";
    # QT_QPA_PLATFORMTHEME = "gtk3";
  };
  environment.shellAliases = {
    ll = "eza -l --color=auto --icons=auto";
    etreeall = "eza --tree";
  };
  programs.bash.enable = true;
  programs.zoxide = {
    enable = true;
    # enableBashIntegration = true;
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
    ];
  };
  hardware.enableRedistributableFirmware = true;
  hardware.enableAllFirmware = true;
  hardware.bluetooth.enable = true;
  networking.firewall = {
    enable = true;
    checkReversePath = false;
    allowedTCPPorts = [ 3923 ];
  };

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    noto-fonts-cjk-serif
    noto-fonts-cjk-sans
    noto-fonts-monochrome-emoji

    liberation_ttf

    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.fira-mono
    nerd-fonts.noto
    nerd-fonts.mononoki
    nerd-fonts.victor-mono

    roboto
    roboto-slab
    roboto-serif
    roboto-mono
  ];
  fonts.fontconfig.useEmbeddedBitmaps = true;
  # fonts.fontDir.enable = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.extraOptions = ''
    extra-substituters = https://devenv.cachix.org
    extra-trusted-public-keys = devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw=
  '';

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?

}
