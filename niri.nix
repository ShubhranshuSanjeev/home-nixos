# ╔══════════════════════════════════════════════════════════╗
# ║  Niri Window Manager — Kanagawa Theme                   ║
# ║  Uses raw KDL config instead of niri-flake settings      ║
# ╚══════════════════════════════════════════════════════════╝
{ config, pkgs, lib, ... }:

let
  # ── Kanagawa palette ──────────────────────────────────────
  c = {
    bg        = "1f1f28";
    bg-dark   = "16161d";
    bg-light  = "2a2a37";
    bg-menu   = "363646";
    fg        = "dcd7ba";
    fg-dim    = "727169";
    blue      = "7e9cd8";
    cyan      = "7fb4ca";
    green     = "76946a";
    magenta   = "957fb8";
    orange    = "ffa066";
    pink      = "d27e99";
    red       = "c34043";
    yellow    = "e6c384";
    wave-blue = "2d4f67";
  };
in
{
  # ── Niri KDL config (raw file) ────────────────────────────
  # Disable niri-flake's config generation so our KDL takes over
  ## programs.niri.settings = null;
  ## programs.niri.config = null;

  ## home.file.".config/niri/config.kdl".source = ./niri/config.kdl;
  programs.niri.config = builtins.readFile ./niri/config.kdl;
  home.file.".local/bin/niri-workspace" = {
    source = ./scripts/niri-workspace.sh;
    executable = true;
  };

  # ── Packages ──────────────────────────────────────────────
  home.packages = with pkgs; [
    swaybg
    wf-recorder
    qimgv
    wl-clipboard
    cliphist             # clipboard history
    brightnessctl
    playerctl
    libnotify
    networkmanagerapplet
    swayosd
    wlsunset
    papirus-icon-theme
  ];

  # ── GTK theming ───────────────────────────────────────────
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    cursorTheme = {
      name = "Adwaita";
      size = 24;
    };
    gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = true;
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };

  # ════════════════════════════════════════════════════════════
  # ██  WAYBAR                                               ██
  # ════════════════════════════════════════════════════════════
  programs.waybar.enable = true;
  xdg.configFile."waybar/config".source = ./waybar/config.jsonc;
  xdg.configFile."waybar/style.css".source = ./waybar/style.css;
  xdg.configFile."waybar/waybar.css".source = ./waybar/waybar.css;

  # ════════════════════════════════════════════════════════════
  # ██  FUZZEL (App Launcher)                                ██
  # ════════════════════════════════════════════════════════════
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        font       = "JetBrainsMono Nerd Font:weight=bold:size=13";
        terminal   = "kitty -e";
        prompt     = ">>  ";
        icon-theme = "Papirus-Dark";
        layer      = "overlay";
        width      = 45;
        lines      = 8;
      };
      colors = {
        background     = "${c.bg}dd";
        text           = "${c.fg}ff";
        prompt         = "${c.blue}ff";
        input          = "${c.fg}ff";
        match          = "${c.cyan}ff";
        selection      = "${c.blue}80";
        selection-text = "${c.fg}ff";
        selection-match = "${c.cyan}ff";
        border         = "${c.blue}ff";
      };
      border = {
        radius = 20;
        width  = 3;
      };
      dmenu = {
        exit-immediately-if-empty = "yes";
      };
    };
  };

  # ════════════════════════════════════════════════════════════
  # ██  MAKO (Notifications)                                 ██
  # ════════════════════════════════════════════════════════════
  services.mako = {
    enable = true;
    settings = {
      font                = "JetBrainsMono Nerd Font 11";
      background-color    = "#${c.bg}ee";
      text-color          = "#${c.fg}";
      border-color        = "#${c.blue}";
      progress-color      = "over #${c.wave-blue}";
      border-size         = 2;
      border-radius       = 12;
      padding             = "12";
      margin              = "10";
      width               = 350;
      height              = 120;
      default-timeout     = 5000;
      group-by            = "app-name";
      max-visible         = 3;
      layer               = "overlay";
      anchor              = "top-right";

      "[urgency=critical]" = {
        border-color    = "#${c.red}";
        default-timeout = 0;
      };
    };
  };

  # ════════════════════════════════════════════════════════════
  # ██  SWAYLOCK (Lock Screen)                               ██
  # ════════════════════════════════════════════════════════════
  programs.swaylock = {
    enable = true;
    settings = {
      color              = "${c.bg-dark}";
      ring-color         = "${c.bg-light}";
      ring-ver-color     = "${c.blue}";
      ring-wrong-color   = "${c.red}";
      ring-clear-color   = "${c.yellow}";
      key-hl-color       = "${c.cyan}";
      bs-hl-color        = "${c.orange}";
      inside-color       = "${c.bg}";
      inside-ver-color   = "${c.bg}";
      inside-wrong-color = "${c.bg}";
      inside-clear-color = "${c.bg}";
      separator-color    = "${c.bg-light}";
      line-color         = "${c.bg-dark}";
      line-ver-color     = "${c.bg-dark}";
      line-wrong-color   = "${c.bg-dark}";
      line-clear-color   = "${c.bg-dark}";
      text-color         = "${c.fg}";
      text-ver-color     = "${c.cyan}";
      text-wrong-color   = "${c.red}";
      text-clear-color   = "${c.yellow}";
      indicator-radius   = 100;
      indicator-thickness = 8;
      show-failed-attempts = true;
      font               = "JetBrainsMono Nerd Font";
      font-size          = 22;
    };
  };
}

