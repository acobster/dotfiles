{ config, pkgs, ... }:

{
  home.username = "tamayo";
  home.homeDirectory = "/home/tamayo";

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (pkgs.lib.getName pkg) [
    "claude-code"
    "slack"
    "vim-solarized8"
    "vim-trailing-whitespace"
    "vim-windowswap"
    "vscode"
  ];

  home.packages = with pkgs; [
    argo-workflows
    (azure-cli.withExtensions [ azure-cli.extensions.ssh ])
    fzf
    claude-code
    curl
    gh
    gimp
    jq
    jujutsu
    k9s
    kubectl
    kubelogin
    mariadb_118
    net-tools
    pkg-config
    (python311.withPackages (ps: with ps; [
      pip
      setuptools
      virtualenv
    ]))
    ripgrep
    silver-searcher-ng
    slack
    syncthing
    tree
    universal-ctags
    vlc
    vscode
    wget
    worktrunk
    xclip
  ];

  imports = [
    ./modules/bash.nix
    ./modules/browsers-amp.nix
    ./modules/direnv.nix
    ./modules/neovim.nix
    ./modules/nix.nix
    ./modules/git.nix
    ./modules/gnome.nix
    ./modules/tmux.nix
    ./modules/ubuntu.nix
  ];

  home.activation = {
    agents = ''
      dotfiles_dir=~/dotfiles/nix/home

      # https://agentsstandard.com/
      ln -sf $dotfiles_dir/agents ~/.agents
    '';
  };

  home.stateVersion = "25.11";
}
