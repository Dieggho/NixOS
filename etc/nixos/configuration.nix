{ config, pkgs, ... }:

let
  myHyprPlugins = pkgs.symlinkJoin {
    name = "hyprland-plugins";
    paths = with pkgs.hyprlandPlugins; [
      hyprbars
      borders-plus-plus
    ];
  };
in

{
  imports =
    [ 
      ./hardware-configuration.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.plymouth.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  
  # Enable Wifi
  networking.hostName = "X1-Carbon"; # Define your hostname.
  networking.wireless.iwd.enable = true;
  networking.networkmanager.enable = false;
 
  # You can choose your kernel simply by setting the boot.kernelPackages option 
  boot.kernelPackages = pkgs.linuxPackages_latest;
  
  # 1. Daemon térmico oficial da Intel (essencial para ultrabooks)
  services.thermald.enable = true;

  # 2. Gerenciamento de energia e frequência (TLP)
  # Desative o power-profiles-daemon se usar GNOME/KDE para evitar conflitos
  services.power-profiles-daemon.enable = false;
  services.tlp = {
    enable = true;
    settings = {
      # Mantém o perfil focado em economia/temperatura baixa
      CPU_SCALING_GOVERNOR_ON_AC = "powersave";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

      CPU_ENERGY_PERF_POLICY_ON_AC = "balance_power";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";

      # Limita o Turbo Boost (principal responsável pelos picos de calor no X1C6)
      CPU_NO_TURBO_ON_AC = 1; # Mude para 1 se quiser silêncio e frio absolutos na tomada
      CPU_NO_TURBO_ON_BAT = 1;

      # Perfil de plataforma da Lenovo (cool / balanced / performance)
      PLATFORM_PROFILE_ON_AC = "balanced";
      PLATFORM_PROFILE_ON_BAT = "low-power";
    };
  };

  # 3. Microcode Intel atualizado
  hardware.cpu.intel.updateMicrocode = true;

  # No X11
  services.xserver.enable = false;

  # Enable Bluetooth
  hardware.bluetooth.enable = false; # enables support for Bluetooth
  hardware.bluetooth.powerOnBoot = false; # powers up the default Bluetooth controller on boot
  services.blueman.enable = false;

  # Set your time zone.
  time.timeZone = "America/Sao_Paulo";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pt_BR.UTF-8";
    LC_IDENTIFICATION = "pt_BR.UTF-8";
    LC_MEASUREMENT = "pt_BR.UTF-8";
    LC_MONETARY = "pt_BR.UTF-8";
    LC_NAME = "pt_BR.UTF-8";
    LC_NUMERIC = "pt_BR.UTF-8";
    LC_PAPER = "pt_BR.UTF-8";
    LC_TELEPHONE = "pt_BR.UTF-8";
    LC_TIME = "pt_BR.UTF-8";
  };

  # Enable services
  services.seatd.enable = true;
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
       command = "${pkgs.cage}/bin/cage -d -s -- gtkgreet -b /home/void/.local/share/Wallpapers/000-NixOS.png";
       user = "void";
      };
    };
  };

  environment.etc."greetd/environments".text = ''
  start-hyprland
  '';

   services.logind.settings.Login = {
   HandleLidSwitchExternalPower = "ignore";
   HandleLidSwitch = "ignore";
   KillUserProcesses = false;
   };

  zramSwap.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.void = {
    isNormalUser = true;
    description = "void";
    extraGroups = [ "wheel" "video" "audio" "storage" "optical" "input" "seat" ];
    packages = with pkgs; [
     # No user packs for now
    ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Enable doas instead of sudo
   security.doas.enable = true;
   security.sudo.enable = false;
   security.polkit.enable = true;

  # Configure doas
   security.doas.extraRules = [{
  	users = [ "void" ];
  	keepEnv = true;
        persist = true;
  }];

  # Enable packages
  programs.udevil.enable = true;
  programs.hyprlock.enable = true;  

  programs.hyprland = {
    enable = true;
  };

  # Default shell
  users.defaultUserShell = pkgs.mksh;
  
  # Dash as sh
  environment.binsh = "${pkgs.dash}/bin/dash";
 
  # Intel configuration
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver # LIBVA_DRIVER_NAME=iHD
      vpl-gpu-rt
    ];
  };

  # Remove defalt packages
  programs.xwayland.enable = false;
  programs.nano.enable = false;

  # List packages installed in system profile. To search, run:
  environment.systemPackages = with pkgs; [
   adwaita-icon-theme
   awww
   brightnessctl
   cage
   deadbeef
   dash
   dconf-editor
   fastfetch
   firefox
   ffmpeg-full
   ffmpegthumbnailer
   foot
   fuzzel
   galculator
   gimp3
   glib
   grim
   gsimplecal
   gtkgreet
   gucharmap
   hyprpicker
   imv
   iwgtk
   kotatogram-desktop
   libnotify
   lm_sensors
   lxtask
   mako
   mousepad
   nvi
   nwg-look
   p7zip
   pavucontrol
   pcmanfm
   python3
   slurp
   transmission_4
   unzip
   waybar
   waypaper
   wf-recorder
  ];

  # Set session environment
  environment.sessionVariables = rec {
    XDG_CACHE_HOME  = "$HOME/.cache";
    XDG_CONFIG_HOME = "$HOME/.config";
    XDG_DATA_HOME   = "$HOME/.local/share";
    XDG_STATE_HOME  = "$HOME/.local/state";
    LIBVA_DRIVER_NAME = "iHD";
    # Not officially in the specification
    XDG_BIN_HOME    = "$HOME/.local/bin";
    QT_WAYLAND_DISABLE_WINDOWDECORATION = 1;
    PATH = "$PATH:${XDG_BIN_HOME}";
    HYPR_PLUGIN_DIR = "${myHyprPlugins}/lib";
  };
 
  # Unbloat system
  nix.optimise.automatic = true;

  nix.settings = {
    auto-optimise-store = true;
    warn-dirty = false;
    experimental-features = [ "nix-command" "flakes" ];
  };

  services.avahi.enable = false;
  services.printing.enable = false;

  # tHIS VALue determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).

  system.stateVersion = "26.11"; # Did you read the comment?
}
