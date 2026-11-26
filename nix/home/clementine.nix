{ config, pkgs, ... }:

{
  home.username = "tamayo";
  home.homeDirectory = "/home/tamayo";

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    chez
    claude-code
    clj-kondo
    cowsay
    curl
    dig
    net-tools
    nodejs_22
    ffmpeg
    freetube
    fzf
    gdu
    gimp-with-plugins
    gnome-calculator
    gnumake
    jq
    kdePackages.ghostwriter
    lolcat
    libreoffice-qt
    libsecret
    lua
    nix-info
    pdfsam-basic
    pi-coding-agent
    pulseaudio
    python3
    ripgrep
    rpi-imager
    ruby
    signal-desktop
    simple-scan
    transmission_4-gtk
    tree
    typora
    vlc
    wget
    xclip
    yt-dlp
    zeal
    zoom-us
  ];

  imports = [
    ./modules/bash.nix
    ./modules/browsers.nix
    ./modules/clojure
    ./modules/colors
    ./modules/direnv.nix
    ./modules/email.nix
    ./modules/ledger.nix
    ./modules/neovim.nix
    ./modules/nix.nix
    ./modules/git.nix
    ./modules/plasma.nix
    ./modules/tmux.nix
  ];

  home.activation = {
    agents = ''
      mkdir -p ~/.config/mcp
      cat > ~/.config/mcp/mcp.json <<EOF
      {
        "mcpServers": {
          "clojure-mcp": {
            "command": "${pkgs.bashInteractive}/bin/bash",
            "args": [
              "-c",
              "mcp-repl"
            ]
          }
        }
      }
      EOF
      ln -fs ~/.config/mcp/mcp.json ~/.pi/agent/mcp.json

      dotfiles_dir=~/dotfiles/nix/home

      # https://agentsstandard.com/
      ln -sf $dotfiles_dir/agents ~/.agents

      ln -sf $dotfiles_dir/pi/agent/models.json ~/.pi/agent/models.json
      ln -sf $dotfiles_dir/pi/agent/config.json ~/.pi/agent/config.json
    '';
  };

  home.file.".pi/agent/extensions/emoji-spinner".source = ./pi/agent/extensions/emoji-spinner;
  home.file.".pi/docs".source = "${pkgs.pi-coding-agent}/lib/node_modules/pi-monorepo/docs";
  home.file.".config/strata/settings.json".source = ./strata/settings.json;

  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (pkgs.lib.getName pkg) [
    "claude-code"
    "discord"
    "typora"
    # TODO replace these vim ones?
    "vim-solarized8"
    "vim-trailing-whitespace"
    "vim-windowswap"
    "zoom"
  ];

  # Ignore project dependency files in syncs.
  # These can be restored easily, and so aren't worth the noise.
  home.file."projects/.stignore".source = ./syncthing/projects.stignore;

  home.stateVersion = "23.11";
}
