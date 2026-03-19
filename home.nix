{ config, pkgs, inputs, ... }:

{
  imports = [
    ./niri.nix
  ];

  home.username = "trividha";
  home.homeDirectory = "/home/trividha";

  home.stateVersion = "24.05"; # Please read the comment before changing.
  nixpkgs.config.allowUnfree = true;

  home.packages = with pkgs; [
    brave
    direnv
    tree
    jq
    bat
    python311
    awscli2
    ripgrep
    htop
    btop
    obs-studio
    qbittorrent
    vlc
    nodejs_20
    prettierd
    docker-compose
    httpie
    yazi
    zoxide
    firefox-devedition

    # Git
    lazygit
    gitu
    git-extras

    # Android development
    android-studio
    flutter
    jdk17

    # dev
    nil
    nixfmt-rfc-style
    mdbook

    # editor
    vscode
    kdePackages.kcalc
    antigravity

    # social
    telegram-desktop
    tor-browser
  ];

  home.file = {
  };

  home.sessionVariables = {
    EDITOR = "nvim";
    NIXOS_OZONE_WL = "1";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zellij = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zsh = {
    enable = true;
    autosuggestion = {
      enable = true;
    };
    enableCompletion = true;
    plugins = [
      {
        name = "vi-mode";
        src = pkgs.zsh-vi-mode;
      }
    ];
    initExtra = "export PATH=$PATH:$HOME/.pub-cache/bin";
  };

  programs.kitty = {
    enable = true;
    extraConfig = "include ~/.config/kitty/kanagawabones.conf";
    settings = {
      font_family = "Iosevka Nerd Font";
      font_size = 16;
      bold_font = "auto";
      italic_font = "auto";
      bold_italic_font = "auto";
      cursor_shape = "block";
      url_color = "#0087bd";
      url_style = "dotted";
      background_opacity = "0.8";
      window_padding_width = "4";
    };
  };

  # Neovim Configuration
  programs.neovim = {
    enable = true;
    plugins = with pkgs.vimPlugins; [
      packer-nvim
    ];
  };
}

