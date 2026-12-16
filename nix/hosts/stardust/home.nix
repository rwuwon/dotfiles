{ config, pkgs, pkgs-unstable, lib, ... }:
# https://nixos-and-flakes.thiscute.world/best-practices/accelerating-dotfiles-debugging
# https://www.foodogsquared.one/posts/2023-03-24-managing-mutable-files-in-nixos/
let
  #pkgsUnstable = import <nixpkgs-unstable> {};
  dotfiles = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nix/dotfiles";
in
{
imports =
  [ # Include the results of the hardware scan.
    ../../modules/nvim.nix
    ../../modules/btop.nix
    #../../modules/scripts.nix
  ];

  xdg.configFile = {
# Use only for testing. Beware of "recursion"!
# Switch between systems by first commenting out BOTH sections
    "bat/config".source = "${dotfiles}/bat/config";
    "tmux/tmux.conf".source = "${dotfiles}/tmux/stardust.conf";
    "fish/config.fish".source = "${dotfiles}/fish/config.fish";
    "fish/conf.d/grc.fish".source = "${dotfiles}/fish/grc.fish";
    "fish/functions/fish_prompt.fish".source = "${dotfiles}/fish/fish_prompt.fish";
    "foot".source = "${dotfiles}/foot";
  };

  targets.genericLinux.enable = true;
  #nixpkgs.config.allowUnfree = true;

  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "io";
  home.homeDirectory = "/home/io";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "25.11"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = with pkgs; [

    sway  # sway 1.12 for window sharing. Add new shortcut to /usr/share/wayland-sessions/
    xdg-desktop-portal-wlr # works for browser & obs. symlink to /usr/libexec/xdg-desktop-portal-wlr after backing up
    #obs-studio-plugins.wlrobs & obs-studio not required; trixie repo is fine


    bat
    btdu
    pkgs-unstable.chawan  #TUI web browser
    cpufetch
    deno
    emoji-picker
    fastfetch
    fishPlugins.done
    fishPlugins.forgit
    fishPlugins.fzf-fish
    #fishPlugins.hydro
    #ghostty
    glow # markdown previewer in terminal
    hello
    pkgs-unstable.kitty
    links2
    #man
    newsboat
    nix
    nix-diff
    #nix-output-monitor # Too buggy
    trippy
    viu
    #youtube-tui
    yt-dlp

    # networking tools
    #mtr # A network diagnostic tool - added in configuration.nix
    #iperf3
    #dnsutils  # `dig` + `nslookup`
    ldns # replacement of `dig`, it provide the command `drill`
    #aria2 # A lightweight multi-protocol & multi-source command-line download utility
    #socat # replacement of openbsd-netcat
    #nmap # A utility for network discovery and security auditing
    ipcalc  # it is a calculator for the IPv4/v6 addresses

    iotop # io monitoring
    iftop # network monitoring

    # Previously via Flatpak:
    anki
    bitwarden-desktop
    pkgs-unstable.joplin-desktop
    #musescore   # Run with: nixGL mscore
    signal-desktop
    stellarium
    telegram-desktop

    # CTF
    cyberchef
    #rockyou
    #qgis
    #googleearth-pro

    # Unfree Packages
    #hello-unfree
    #zoom-us

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    (writeShellScriptBin "my-hello" ''
      echo "Hello, ${config.home.username}!"
    '')

    (writeShellScriptBin "ho" ''
      echo -e "\thome-manager switch --flake ~/nix/hosts/stardust\n"
      home-manager switch --flake ~/nix/hosts/stardust
    '')

    (writeShellScriptBin "hov" ''
      echo -e "\thome-manager switch -v --flake ~/nix/hosts/stardust\n"
      home-manager switch -v --flake ~/nix/hosts/stardust
    '')
  ];

#  nixpkgs.config.allowUnfreePredicate = pkg:
#    builtins.elem (lib.getName pkg) [
#      # Add additional package names here
#      "hello-unfree"
#      "zoom-us"
#    ];

#  { nixpkgs.config.allowUnfreePredicate = pkg:
#    builtins.elem (lib.getName pkg) [
#      "example-unfree-package"
#  ];
#  }


  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
    ".bash_aliases".text = ''
      alias f='fish'
      '';

    ".config/kitty/kitty.conf".text = ''
      enable_audio_bell no
      font_family hack
      font_size 12
      text_composition_strategy 1.5 0
      map shift+page_up scroll_page_up
      map shift+page_down scroll_page_down
      cursor_shape block
      map ctrl+shift+y kitten hints --program @
    '';
#    ".config/tmux/tmux.conf".source = config.lib.file.mkOutOfStoreSymlink "/home/${config.home.username}/dotfiles/tmux/tmux.conf";
#    ".config/fish/config.fish".source = config.lib.file.mkOutOfStoreSymlink "/home/${config.home.username}/dotfiles/fish/config.fish";
#    ".config/fish/conf.d/grc.fish".source = /home/${config.home.username}/dotfiles/fish/grc.fish;
#    ".config/fish/functions/fish_prompt.fish".source = /home/${config.home.username}/dotfiles/fish/fish_prompt.fish;
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/io/etc/profile.d/hm-session-vars.sh
  #
#  home.sessionVariables = {
#    # EDITOR = "vim";
#  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

}
