{
  inputs,
  config,
  pkgs,
  git-config-dir,
  ...
}:
let
  mkAppConfigSymlink =
    subdirPath:
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/${git-config-dir}/app_configs/${subdirPath}";
in
{
  imports = [
    inputs.noctalia.homeModules.default
  ];

  home.username = "andrew";
  home.homeDirectory = "/home/andrew";
  home.sessionVariables.EDITOR = "hx";

  # user frontend, auto detects and mounts usb devices
  services.udiskie.enable = true;

  # Import files from the current configuration directory into the Nix
  # store, and create symbolic links pointing to those store files in
  # the Home directory.

  # home.file.".config/i3/wallpaper.jpg".source = ./wallpaper.jpg;

  # Import the scripts directory into the Nix store, and recursively
  # generate symbolic links in the Home directory pointing to the files
  # in the store. home.file.".config/i3/scripts" = {
  #   source = ./scripts; recursive = true; # link recursively
  #   executable = true; # make all files executable
  # };

  # encode the file content in nix configuration file directly
  # home.file.".xxx".text = ''
  #     xxx '';

  # Packages that should be installed to the user profile.
  home.packages = with pkgs; [
    # aesthetics
    everforest-cursors
    fastfetch

    # dev utils
    lazygit
    devenv

    # networking tools
    dnsutils # `dig` + `nslookup`
    nmap # A utility for network discovery and security auditing

    # hardware
    lm_sensors # for `sensors` command
    pciutils # lspci
    usbutils # lsusb

    # media
    kdePackages.kdenlive
    gpu-screen-recorder

    # misc apps
    brave
    gnome-calculator
  ];

  # video player
  programs.mpv = {
    enable = true;
  };

  # Enable XDG base dir management
  xdg.enable = true;
  xdg.configFile."niri/config.kdl".source = (mkAppConfigSymlink "niri/config.kdl");

  xdg.configFile."noctalia/palettes/clockwork_amber.json".source = (
    mkAppConfigSymlink "noctalia/clockwork_amber.json"
  );
  xdg.configFile."noctalia/config.toml".source = (mkAppConfigSymlink "noctalia/config.toml");

  programs.helix = {
    enable = true;
    settings = {
      theme = "gruvbox-material";
      editor.cursor-shape = {
        insert = "bar";
        normal = "block";
        select = "underline";
      };
    };
    languages.language = [
      {
        name = "c";
        auto-format = true;
      }
      {
        name = "nix";
        auto-format = true;
        formatter.command = "${pkgs.nixfmt}/bin/nixfmt";
      }
      {
        name = "devicetree";
        auto-format = true;
      }
      {
        name = "yaml";
        auto-format = true;
      }
    ];
  };

  programs.noctalia = {
    enable = true;
  };

  programs.ghostty = {
    enable = true;

    settings = {
      confirm-close-surface = false;
    };
  };

  programs.yazi = {
    enable = true;
    keymap = {
      mgr.prepend_keymap = [
        {
          on = [
            "g"
            "m"
          ];
          run = "cd /run/media/$USER";
          desc = "Go to media";
        }
      ];
    };
    settings = {
      mgr = {
        sort_by = "natural";
      };
    };
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "Andrew Organist";
      email = "aorganist@protonmail.com";
    };
  };

  programs.bash = {
    enable = true;
    enableCompletion = true;
    # TODO add your custom bashrc here
    bashrcExtra = ''
      export PATH="$PATH:$HOME/bin:$HOME/.local/bin:$HOME/go/bin"
      eval "$(devenv hook bash)"
    '';

    # set some aliases, feel free to add more or remove some
    shellAliases = {
      nrs = "sudo nixos-rebuild switch";
      gc = "sudo nix-collect-garbage -d";
      rep = "cd ~/repos";
      y = "yazi";
    };
  };

  programs.brave = {
    enable = true;
    extensions = [
      { id = "ghmbeldphafepmbegfdlkpapadhbakde"; } # proton pass
      { id = "gighmmpiobklfepjocnamgkkbiglidom"; } # ad block
      { id = "dphilobhebphkdjbpfohgikllaljmgbn"; } # simplelogin
      { id = "hfjbmagddngcpeloejdejnfgbamkjaeg"; } # vimium C
    ];
  };

  # This value determines the home Manager release that your
  # configuration is compatible with. This helps avoid breakage when a
  # new home Manager release introduces backwards incompatible changes.
  #
  # You can update home Manager without changing this value. See the
  # home Manager release notes for a list of state version changes in
  # each release.
  home.stateVersion = "26.05";
}
