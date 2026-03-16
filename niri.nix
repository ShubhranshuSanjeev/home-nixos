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
  programs.niri.config = null;

  home.file.".config/niri/config.kdl".source = ./niri/config.kdl;

  # ── Packages ──────────────────────────────────────────────
  home.packages = with pkgs; [
    swaybg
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
  programs.waybar = {
    enable = true;
    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        height = 38;
        margin-top = 6;
        margin-left = 10;
        margin-right = 10;
        spacing = 0;

        modules-left   = [ "niri/workspaces" "niri/window" ];
        modules-center = [ "clock" ];
        modules-right  = [ "tray" "pulseaudio" "network" "battery" "custom/power" ];

        "niri/workspaces" = {
          format = "{icon}";
          format-icons = {
            active  = "";
            default = "";
            urgent  = "";
          };
        };

        "niri/window" = {
          format = "{}";
          max-length = 40;
        };

        clock = {
          format = "  {:%H:%M}";
          format-alt = "  {:%A, %B %d}";
          tooltip-format = "<tt><small>{calendar}</small></tt>";
        };

        pulseaudio = {
          format = "{icon}  {volume}%";
          format-muted = "󰝟  muted";
          format-icons = {
            headphone = "󰋋";
            default   = [ "" "" "󰕾" ];
          };
          on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        };

        network = {
          format-wifi         = "󰤨  {essid}";
          format-ethernet     = "󰈀  {ifname}";
          format-disconnected = "󰤭  offline";
          tooltip-format      = "{ipaddr}/{cidr} via {gwaddr}";
        };

        battery = {
          states = { warning = 30; critical = 15; };
          format          = "{icon}  {capacity}%";
          format-charging = "󰂄  {capacity}%";
          format-plugged  = "󰂄  {capacity}%";
          format-icons    = [ "󰁺" "󰁻" "󰁽" "󰁿" "󰂁" "󰁹" ];
        };

        tray = { icon-size = 16; spacing = 8; };

        "custom/power" = {
          format   = "⏻";
          tooltip  = false;
          on-click = "niri msg action quit";
        };
      };
    };

    style = ''
      * {
        font-family: "JetBrainsMono Nerd Font", "FiraCode Nerd Font", sans-serif;
        font-size: 13px;
        min-height: 0;
      }

      window#waybar {
        background: rgba(31, 31, 40, 0.85);
        border-radius: 12px;
        border: 1px solid rgba(126, 156, 216, 0.3);
        color: #${c.fg};
      }

      tooltip {
        background: #${c.bg-dark};
        border: 1px solid #${c.bg-menu};
        border-radius: 8px;
        color: #${c.fg};
      }

      #workspaces button {
        padding: 0 8px;
        color: #${c.fg-dim};
        border: none;
        border-radius: 8px;
        margin: 4px 2px;
        transition: all 0.2s ease;
      }
      #workspaces button.active {
        color: #${c.blue};
        background: rgba(126, 156, 216, 0.15);
      }
      #workspaces button.urgent {
        color: #${c.red};
        background: rgba(195, 64, 67, 0.15);
      }
      #workspaces button:hover {
        background: rgba(126, 156, 216, 0.1);
        color: #${c.cyan};
      }

      #window {
        padding: 0 12px;
        color: #${c.fg-dim};
        font-style: italic;
      }

      #clock {
        padding: 0 14px;
        color: #${c.cyan};
        font-weight: bold;
      }

      #pulseaudio { padding: 0 10px; color: #${c.magenta}; }
      #pulseaudio.muted { color: #${c.fg-dim}; }

      #network { padding: 0 10px; color: #${c.green}; }
      #network.disconnected { color: #${c.red}; }

      #battery { padding: 0 10px; color: #${c.yellow}; }
      #battery.warning { color: #${c.orange}; }
      #battery.critical {
        color: #${c.red};
        animation: blink 1s linear infinite;
      }
      @keyframes blink { to { color: #${c.fg}; } }

      #tray { padding: 0 8px; }
      #tray > .passive { -gtk-icon-effect: dim; }

      #custom-power { padding: 0 12px 0 6px; color: #${c.pink}; }
      #custom-power:hover { color: #${c.red}; }
    '';
  };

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

