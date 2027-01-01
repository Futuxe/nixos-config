{ config, pkgs, lib, ... }:

let
  # Caelestia shell settings for the 2.6.x shell shipped in nixpkgs.
  caelestiaShellSettings = {
    appearance = {
      anim.durations.scale = 1;
      padding.scale = 1;
      rounding.scale = 1;
      spacing.scale = 1;
      transparency = {
        enabled = true;
        base = 0.88;
        layers = 0.45;
      };
    };

    background = {
      enabled = true;
      wallpaperEnabled = true;
      desktopClock.enabled = false;
      visualiser = {
        enabled = true;
        autoHide = true;
        blur = true;
        rounding = 1;
        spacing = 1;
      };
    };

    bar = {
      persistent = true;
      showOnHover = true;
      dragThreshold = 20;
      activeWindow = {
        compact = false;
        inverted = false;
        showOnHover = true;
      };
      clock = {
        background = false;
        showDate = true;
        showIcon = true;
        showSeconds = false;
      };
      tray = {
        background = false;
        recolour = false;
        compact = true;
      };
      workspaces = {
        shown = 5;
        activeIndicator = true;
        occupiedBg = false;
        showUnoccupied = true;
        perMonitor = true;
        showWindows = true;
        maxWindowIcons = 5;
        activeTrail = true;
      };
      entries = [
        { id = "logo"; enabled = true; }
        { id = "workspaces"; enabled = true; }
        { id = "spacer"; enabled = true; }
        { id = "activeWindow"; enabled = true; }
        { id = "spacer"; enabled = true; }
        { id = "tray"; enabled = true; }
        { id = "clock"; enabled = true; }
        { id = "statusIcons"; enabled = true; }
        { id = "power"; enabled = true; }
      ];
      statusIcons = [
        { id = "lockStatus"; enabled = false; }
        { id = "audio"; enabled = true; }
        { id = "microphone"; enabled = true; }
        { id = "kbLayout"; enabled = false; }
        { id = "network"; enabled = true; }
        { id = "bluetooth"; enabled = true; }
        { id = "battery"; enabled = false; }
      ];
    };

    general = {
      idle.timeouts = [ { timeout = 600; idleAction = "lock"; } ];
      showOverFullscreen = false;
      apps = {
        terminal = [ "kitty" ];
        audio = [ "pwvucontrol" ];
        playback = [ "mpv" ];
        explorer = [ "thunar" ];
      };
    };

    launcher = {
      enabled = true;
      showOnHover = false;
      maxShown = 7;
      maxWallpapers = 9;
      useFuzzy = {
        apps = true;
        actions = true;
        schemes = true;
        variants = true;
        wallpapers = true;
      };
      favouriteApps = [
        "helium.desktop"
        "code.desktop"
        "vesktop.desktop"
        "spotify.desktop"
        "steam.desktop"
        "prismlauncher.desktop"
        "kitty.desktop"
        "thunar.desktop"
      ];
    };

    dashboard = {
      enabled = true;
      showOnHover = true;
      showDashboard = true;
      showMedia = true;
      showPerformance = true;
      showWeather = false;
      performance = {
        showBattery = false;
        showGpu = true;
        showCpu = true;
        showMemory = true;
        showStorage = true;
        showNetwork = true;
      };
    };

    utilities = {
      enabled = true;
      maxToasts = 4;
      showOnHover = true;
    };

    sidebar = {
      enabled = true;
      showOnHover = false;
    };
  };

  # Special-workspace shortcuts (Super+M / Super+D / Ctrl+Shift+Esc) need to know
  # which apps to launch on NixOS, since "discord", "spicetify" and "foot" are not our setup.
  caelestiaCliSettings = {
    toggles = {
      communication = {
        discord.enable = false;
        whatsapp.enable = false;
        vesktop = {
          enable = true;
          match = [ { class = "vesktop"; } ];
          command = [ "vesktop" ];
          move = true;
        };
      };
      music = {
        spotify = {
          enable = true;
          match = [ { class = "Spotify"; } { initial_title = "Spotify"; } ];
          command = [ "spotify" ];
          move = true;
        };
        feishin.enable = false;
      };
      sysmon = {
        btop = {
          enable = true;
          match = [ { class = "btop"; } ];
          command = [ "kitty" "--class" "btop" "-T" "btop" "btop" ];
        };
      };
      todo.todoist.enable = false;
    };
  };

in
{
  home.username = "rj";
  home.homeDirectory = "/home/rj";
  home.stateVersion = "26.11";

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 24;
  };

  gtk = {
    enable = true;
    theme.name = "adw-gtk3-dark";
    iconTheme.name = "Papirus-Dark";
    font = {
      name = "Noto Sans";
      size = 10;
    };
  };

  home.sessionVariables = {
    EDITOR = "code --wait";
    VISUAL = "code --wait";
    BROWSER = "helium";
    TERMINAL = "kitty";
    NIXOS_OZONE_WL = "1";
  };

  xdg.enable = true;

  # All Caelestia Hyprland files are vendored under ./caelestia/hypr and symlinked
  # into ~/.config/hypr. Dynamic colour changes still write scheme/current.lua in
  # your home directory as usual.
  xdg.configFile = {
    "hypr" = { source = ./caelestia/hypr; recursive = true; };
    "caelestia/hypr-vars.lua".text = ''
      -- Personal overrides for the Caelestia Hyprland variables.
      return {
          cursorTheme     = "Bibata-Modern-Ice",
          cursorSize      = 24,
          sleepGestureCmd = "systemctl suspend",
      }
    '';

    "caelestia/hypr-user.lua".text = ''
      -- rj's personal Hyprland tweaks. This file loads after the Caelestia defaults.

      -- Let Qt apps find the qtengine platform theme written by Caelestia's theming.
      hl.env("QT_PLUGIN_PATH", "${pkgs.qtengine}/lib/qt-6/plugins")

      -- Caelestia's upstream startup file assumes Arch paths for polkit. Start the
      -- NixOS polkit agent instead so password prompts and privilege requests work.
      hl.on("hyprland.start", function()
          hl.exec_cmd("${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1")
      end)

      -- Caelestia's default app shortcuts call "caelestia app", which is not in the
      -- nixpkgs CLI. Rebind the same shortcuts directly to our installed apps.
      local function rebind(keys, command)
          hl.unbind(keys)
          hl.bind(keys, hl.dsp.exec_cmd(command))
      end

      rebind("SUPER + B", "moonlight")
      rebind("SUPER + F1", "kitty --hold less ~/Desktop-keys.txt")
      rebind("SUPER + T", "kitty")
      rebind("SUPER + W", "helium")
      rebind("SUPER + C", "code")
      rebind("SUPER + E", "thunar")
      rebind("CTRL + ALT + V", "pwvucontrol")

      -- Tap Super for the launcher (Caelestia default), and also allow Super+Space.
      hl.bind("SUPER + SPACE", hl.dsp.global("caelestia:launcher"))
    '';

    "caelestia/default-shell.json".text = builtins.toJSON caelestiaShellSettings;
    "caelestia/cli.json".text = builtins.toJSON caelestiaCliSettings;

    "kitty/kitty.conf".source = ./kitty.conf;
    "btop/btop.conf".source = ./caelestia/btop.conf;
    "fastfetch/config.jsonc".source = ./caelestia/fastfetch.jsonc;
  };

  home.file = {
    "Pictures/Wallpapers/caelestia.webp".source = ./wallpapers/caelestia.webp;
    "Desktop/START-HERE.md".source = ./GUIDE.md;
  };

  programs.starship = {
    enable = true;
    settings = builtins.fromTOML (builtins.readFile ./caelestia/starship.toml);
  };

  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      pull.rebase = false;
      core.editor = "code --wait";
    };
  };

  programs.bash = {
    enable = true;

    shellAliases = {
      # Everyday quality-of-life
      ls = "eza --group-directories-first --icons";
      ll = "eza -lah --group-directories-first --icons";
      la = "eza -lah --group-directories-first --icons";

      rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#nixos";
      update = "sudo nix flake update --flake /etc/nixos && sudo nixos-rebuild switch --flake /etc/nixos#nixos";
      nixconfig = "sudoedit /etc/nixos/configuration.nix";
    };

    initExtra = ''
      # Caelestia dynamic terminal colours (new terminals inherit the current theme)
      if [ -r "$HOME/.local/state/caelestia/sequences.txt" ]; then
        command cat "$HOME/.local/state/caelestia/sequences.txt"
      fi

      # Shell prompt and smarter navigation
      if command -v starship >/dev/null 2>&1; then
        eval "$(starship init bash)"
      fi
      if command -v zoxide >/dev/null 2>&1; then
        eval "$(zoxide init bash)"
      fi
      if command -v fzf >/dev/null 2>&1; then
        eval "$(fzf --bash 2>/dev/null)" || true
      fi

      # Show a compact system summary in new interactive terminals.
      if [ -t 1 ] && [ -z "''${FASTFETCH_SHOWN:-}" ] && command -v fastfetch >/dev/null 2>&1; then
        export FASTFETCH_SHOWN=1
        fastfetch --config "$HOME/.config/fastfetch/config.jsonc" 2>/dev/null || true
      fi
    '';
  };

  home.file."Desktop-keys.txt".source = ./keys.txt;
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = [ "helium.desktop" ];
      "x-scheme-handler/http" = [ "helium.desktop" ];
      "x-scheme-handler/https" = [ "helium.desktop" ];
      "inode/directory" = [ "thunar.desktop" ];
      "video/mp4" = [ "mpv.desktop" ];
      "video/x-matroska" = [ "mpv.desktop" ];
      "audio/mpeg" = [ "mpv.desktop" ];
      "text/plain" = [ "code.desktop" ];
    };
  };
}
