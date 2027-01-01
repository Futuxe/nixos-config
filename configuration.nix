# rj's NixOS system configuration.
#
# New desktop:  Hyprland + Caelestia shell (default session)
# Fallback:     KDE Plasma 6 (still installed; pick it from the login screen)
#
# To apply changes after editing this file, run:  rebuild

{ config, pkgs, lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./rj-login
  ];

  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      obs-vkcapture
    ];
  };
 


# ---------------------------------------------------------------- boot / hardware
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  hardware.cpu.amd.updateMicrocode = true;
  hardware.enableRedistributableFirmware = true;

  # AMD RX 7800 XT: Mesa/Vulkan, including 32-bit for Steam and Minecraft runtimes.
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  services.xserver.videoDrivers = [ "amdgpu" ];

  # ---------------------------------------------------------------- networking
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  # ---------------------------------------------------------------- locale / time
  time.timeZone = "Europe/Warsaw";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pl_PL.UTF-8";
    LC_IDENTIFICATION = "pl_PL.UTF-8";
    LC_MEASUREMENT = "pl_PL.UTF-8";
    LC_MONETARY = "pl_PL.UTF-8";
    LC_NAME = "pl_PL.UTF-8";
    LC_NUMERIC = "pl_PL.UTF-8";
    LC_PAPER = "pl_PL.UTF-8";
    LC_TELEPHONE = "pl_PL.UTF-8";
    LC_TIME = "pl_PL.UTF-8";
  };

  console.keyMap = "us";
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # ---------------------------------------------------------------- desktops / login
  services.xserver.enable = true;

  # KDE Plasma stays installed as the safe fallback session.
  services.desktopManager.plasma6.enable = true;

  # SDDM offers both sessions. Hyprland is preselected; Plasma can be chosen on the login screen.
  services.displayManager.sddm.enable = true;
  services.displayManager.defaultSession = "hyprland-uwsm";

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    withUWSM = true;
  };

  # ---------------------------------------------------------------- audio (PipeWire)
  security.rtkit.enable = true;
  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # ---------------------------------------------------------------- desktop services
  programs.dconf.enable = true;
  programs.firefox.enable = true;
  programs.steam.enable = true;
  programs.gamemode.enable = true;

  services.tailscale.enable = true;
  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = false;
    openFirewall = false;
    settings = {
      origin_web_ui_allowed = "pc";
      capture = "wlr";
      upnp = "disabled";
    };
  };
  networking.firewall.interfaces.tailscale0 = {
    allowedTCPPorts = [ 47984 47989 48010 8080 ];
    allowedUDPPorts = [ 47998 47999 48000 48002 48010 ];
    allowedUDPPortRanges = [ { from = 40000; to = 40100; } ];
  };

  # moonlight-web-stream: browser frontend for Sunshine, served over the tailnet.
  # Host networking lets it reach Sunshine on localhost and advertise the tailscale IP.
  virtualisation.docker.enable = true;
  virtualisation.oci-containers = {
    backend = "docker";
    containers.moonlight-web = {
      image = "mrcreativ3001/moonlight-web-stream:latest";
      autoStart = true;
      extraOptions = [ "--network=host" ];
      volumes = [ "moonlight-server:/moonlight-web/server" ];
      environment = {
        WEBRTC_PORT_RANGE = "40000:40100";
        WEBRTC_NAT_1TO1_HOST = "100.102.248.58";
      };
    };
  };

  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.gnome.gnome-keyring.enable = true;
  services.fstrim.enable = true;
  services.printing.enable = true;

  # Flatpak is used for Dawn (the Minecraft launcher formerly called Feather).
  services.flatpak.enable = true;
  xdg.portal.enable = true;

  services.hardware.openrgb.enable = true;
  security.pam.services.caelestia = {};

  # ---------------------------------------------------------------- fonts / theming
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
    nerd-fonts.caskaydia-cove
    material-symbols
    rubik
  ];

  # ---------------------------------------------------------------- user account
  users.users.rj = {
    isNormalUser = true;
    description = "rj";
    extraGroups = [ "networkmanager" "wheel" "video" "render" ];
  };

  # ---------------------------------------------------------------- system packages
  environment.systemPackages = with pkgs; [
    # Caelestia shell + CLI and the pieces its Hyprland session launches
    caelestia-shell
    caelestia-cli
    gnome-keyring
    polkit_gnome
    opencode vim kdePackages.kate mangohud fuzzel bluez discord
    playerctl
    hyprpicker
    trash-cli
    cliphist
    wl-clipboard
    libnotify
    xdg-desktop-portal-gtk

    # Cursors / GTK / Qt theming
    bibata-cursors
    adw-gtk3
    papirus-icon-theme
    papirus-folders
    qtengine
    kdePackages.qtwayland

    # File manager
    thunar
    thunar-volman
    tumbler
    gvfs

    # Audio routing — the native answer to Voicemeeter
    pulsemeeter
    easyeffects
    qpwgraph
    pwvucontrol
    pavucontrol

    # Daily applications and tools
    vice
    moonlight-qt    
    (callPackage ./helium.nix {})
    vscode
    vesktop
    prismlauncher
    spotify
    mpv
    vlc
    libreoffice
    mission-center
    ffmpeg
    kitty
    neovim
    tmux
    fish
    git
    python3
    nodejs
    ripgrep
    fd
    fzf
    zoxide
    bat
    eza
    starship
    fastfetch
    btop
    htop
    nvtop
    jq
    yq
    tree
    unzip
    zip
    p7zip
    curl
    wget
  ];

  # Make Electron and Firefox prefer Wayland in both sessions.
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
  };

  # ---------------------------------------------------------------- nix
  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];


  system.stateVersion = "26.11";
}
