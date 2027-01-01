{ isWSL, isNvidiaGPU, ... }:

{ lib, pkgs, ... }:
{
  accounts = {
    email.accounts.Personal = {
      primary = true;
      address = "nils.juto@posteo.se";
      userName = "nilsjuto@posteo.net";
      realName = "Nils Juto";
      passwordCommand = "secret-tool lookup email nils.juto@posteo.se";

      smtp.host = "posteo.de";
      imap.host = "posteo.de";

      aerc.enable = true;
      thunderbird.enable = true;
    };

    contact = {
      basePath = "Documents/Contacts";

      accounts.Personal = {
        remote = {
          type = "carddav";
          url = "https://posteo.de:8843/addressbooks/nilsjuto/default";
          userName = "nilsjuto@posteo.net";
          passwordCommand = [
            "secret-tool"
            "lookup"
            "email"
            "nils.juto@posteo.se"
          ];
        };

        vdirsyncer.enable = true;
        khard.enable = true;
        khal.enable = true;
        thunderbird.enable = true;
      };
    };

    calendar = {
      basePath = "Documents/Calendars";

      accounts.Personal = {
        remote = {
          type = "caldav";
          url = "https://posteo.de:8843/addressbooks/nilsjuto/default";
          userName = "nilsjuto@posteo.net";
          passwordCommand = [
            "secret-tool"
            "lookup"
            "email"
            "nils.juto@posteo.se"
          ];
        };

        vdirsyncer.enable = true;
        khal.enable = true;
        thunderbird.enable = true;
      };

      accounts.School = {
        local = {
          type = "singlefile";
        };

        khal.enable = true;
      };
    };
  };

  programs = {
    aerc = {
      enable = false;

      extraConfig = {
        general.unsafe-accounts-conf = true;
        filters = {
          "text/plain" = "wrap -w 100 | colorize";
          "text/html" = "! w3m -I UTF-8 -T text/html";
          "application/pdf" = "pdftoppm -singlefile | viu -";
          # "text/calendar" = "calendar";
        };

        compose = {
          reply-to-self = false;
          address-book-cmd = "khard email --parsable --search-in-source-files --remove-first-line %s";
        };
      };

      extraAccounts.Personal.folders-sort = [
        "INBOX"
        "Archive"
        "Sent"
        "Drafts"
        "Trash"
      ];

      templates = {
        new_message = ''
          Goddag,



          Vänliga hälsningar,
          Nils
        '';

        quoted_reply = ''
          Hej igen,

          {{quote .OriginalText}}
        '';
      };
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    git = {
      enable = true;
      settings = {
        user = {
          name = "Nils Juto";
          email = "nils.juto@posteo.se";
        };
        advice.defaultBranchName = false;
        help.autocorrect = true;
        merge.conflictStyle = "zdiff3";
      };
      ignores = [
        "nils-testing"
        ".direnv"
      ];
      signing = {
        format = "openpgp";
        signByDefault = false;
      };
    };

    khard.enable = true;
    khal.enable = true;
    vdirsyncer.enable = true;

    fish = {
      enable = true;
      shellAliases = {
        lg = "lazygit";
        nxsh = "nix-shell --run fish -p";
        "..." = "cd ../..";
        "...." = "cd ../../..";
        cdd = "cd (mktemp -d)";
        clc = "cloc --vcs git .";
      };

      binds = {
        "alt-t".erase = true;
        "alt-t".command = "fish_commandline_prepend tldr";
      };

      functions = {
        zigdir = "zig any list-installed | grep (zig version) | sed 's/^[^ ]*\\t//'";
        fish_greeting = "";
        fish_prompt = ''
          #Save the return status of the previous command
          set -l last_pipestatus $pipestatus
          set -lx __fish_last_status $status # Export for __fish_print_pipestatus.

          if not set -q __fish_git_prompt_show_informative_status
                  set -g __fish_git_prompt_show_informative_status 1
          end
          if not set -q __fish_git_prompt_hide_untrackedfiles
                  set -g __fish_git_prompt_hide_untrackedfiles 1
          end
          if not set -q __fish_git_prompt_color_branch
                  set -g __fish_git_prompt_color_branch magenta --bold
          end
          if not set -q __fish_git_prompt_showupstream
                  set -g __fish_git_prompt_showupstream informative
          end
          if not set -q __fish_git_prompt_color_dirtystate
                  set -g __fish_git_prompt_color_dirtystate blue
          end
          if not set -q __fish_git_prompt_color_stagedstate
                  set -g __fish_git_prompt_color_stagedstate yellow
          end
          if not set -q __fish_git_prompt_color_invalidstate
                  set -g __fish_git_prompt_color_invalidstate red
          end
          if not set -q __fish_git_prompt_color_untrackedfiles
                  set -g __fish_git_prompt_color_untrackedfiles $fish_color_normal
          end
          if not set -q __fish_git_prompt_color_cleanstate
                  set -g __fish_git_prompt_color_cleanstate green --bold
          end

          if functions -q fish_is_root_user; and fish_is_root_user
                  printf '%s@%s %s%s%s# ' $USER (prompt_hostname) (set -q fish_color_cwd_root
                                                                       and set_color $fish_color_cwd_root
                                                                       or set_color $fish_color_cwd) \
                          (prompt_pwd) (set_color --reset)
          else
                  set -l status_color (set_color $fish_color_status)
                  set -l statusb_color (set_color --bold $fish_color_status)
                  set -l pipestatus_string (__fish_print_pipestatus "[" "]" "|" "$status_color" "$statusb_color" $last_pipestatus)

                  printf '[%s] %s%s@%s %s%s %s%s%s %s\n> ' (date "+%H:%M:%S") (set_color brblue) \
                          $USER (prompt_hostname) (set_color $fish_color_cwd) (prompt_pwd -D 100) $pipestatus_string \
                          (fish_vcs_prompt) (set_color --reset)
          end
        '';
      };
    };

    helix = {
      enable = true;
      defaultEditor = true;
      settings = {
        theme = {
          light = "ayu_light";
          dark = "ayu_dark";
        };
        editor = {
          soft-wrap.enable = true;
          line-number = "relative";
          scrolloff = 3;
          rulers = [
            80
            100
            120
          ];

          auto-save = {
            after-delay.enable = false;
            after-delay.timeout = 150;
          };
        };

        keys.normal = {
          space.q = "@<esc>ms{ms{i<esc>llic1::<esc>mami<esc>vh<esc>a<esc>vl<esc>";
        };

      };
    };

    ghostty = {
      enable = !isWSL;
      enableFishIntegration = true;
      settings = {
        theme = "light:Ayu Light,dark:Ayu";
        font-size = 11;
        keybind = [
          "ctrl+shift+p=jump_to_prompt:-1"
          "ctrl+shift+n=jump_to_prompt:1"

          "shift+arrow_up=scroll_page_lines:-1"
          "shift+arrow_down=scroll_page_lines:1"
        ];
        notify-on-command-finish = "unfocused";
        notify-on-command-finish-action = "notify";
        notify-on-command-finish-after = "1m";
        shell-integration-features = "ssh-env, ssh-terminfo";
      };
    };

    anki = {
      enable = !isWSL;

      answerKeys = [
        {
          ease = 1;
          key = "Z";
        }
      ];

      hideTopBar = true;
      hideTopBarMode = "fullscreen";
      reduceMotion = true;
      minimalistMode = true;

      style = "native";
      # videoDriver = "vulkan"; # NOTE: Broken since 26.05

      profiles = {
        "Nils" = {
          default = true;
          sync = {
            username = "nilsjuto@posteo.net";
            keyFile = "/home/nilsj/.secrets/anki_key";
          };
        };
        "testing" = { };
      };
    };

    qutebrowser = {
      enable = !isWSL;
      extraConfig = ''
        c.hints.chars = "arstneio"
        c.scrolling.smooth = True

        config.bind('<Alt-Shift-u>', 'spawn --userscript qute-keepassxc --key 9C8CABD21F883265A81D231F433555B09CA77C0D', mode='insert')
        config.bind('pw', 'spawn --userscript qute-keepassxc --key 9C8CABD21F883265A81D231F433555B09CA77C0D', mode='normal')

        c.url.searchengines = {
          "DEFAULT": "https://duckduckgo.com/?q={}",
          "g": "https://www.google.ie/search?q={}",
          "m": "https://www.openstreetmap.org/search?query={}",
          "y": "http://www.youtube.com/results?search_query={}",
          "tw": "https://www.twitch.tv/search?term={}",
          "ws": "https://sv.wikipedia.org/w/index.php?search={}",
          "we": "https://en.wikipedia.org/w/index.php?search={}",
          "lol": "https://leagueoflegends.fandom.com/wiki/{}",
          "reddit": "https://www.reddit.com/search/?q={}",
          "sub": "https://www.reddit.com/r/{}",
          "mdn": "https://developer.mozilla.org/en-US/search?q={}",
          "sv": "https://svenska.se/tre/?sok={}",
          "en": "https://www.merriam-webster.com/dictionary/{}",
          "syn": "https://www.synonymer.se/sv-syn/{}",
          "u": "https://u.gg/lol/profile/euw1/{}/overview",
          "ensve": "https://sv.glosbe.com/en/sv/{}",
          "sveen": "https://sv.glosbe.com/sv/en/{}",
          "osrs": "https://oldschool.runescape.wiki/w/{}",
          "ol": "https://onelook.com/?w={}",
          "counter": "https://u.gg/lol/champions/{}/counter?region=euw1&rank=diamond_plus",
          "pro": "https://probuildstats.com/champion/{}",
          "hm": "https://search.nixos.org/options?query={}&source=home_manager",
          "opts": "https://search.nixos.org/options?query={}",
          "pkgs": "https://search.nixos.org/packages?query={}",
          "arch": "https://wiki.archlinux.org/title/{}",
        }
      '';
    };

    gpg.enable = true;

    keepassxc = {
      enable = true;
      settings = {
        Browser.Enabled = true;
        Security.LockDatabaseIdle = false;
      };
    };
  };

  xdg = {
    terminal-exec = {
      enable = !isWSL;
      settings.default = [ "ghostty.desktop" ];
    };

    mimeApps = {
      enable = true;
      defaultApplications = {
        "audio/*" = "vlc.desktop";
        "video/*" = "vlc.desktop";

        "x-scheme-handler/mailto" = "thunderbird.desktop";
        "x-scheme-handler/mid" = "thunderbird.desktop";
        "message/rfc822" = "thunderbird.desktop";
        "x-scheme-handler/net.thunderbird" = "thunderbird.desktop";
        "x-scheme-handler/http" = "firefox-esr.desktop";
        "text/html" = "firefox-esr.desktop";
        "application/xhtml+xml" = "firefox-esr.desktop";
        "x-scheme-handler/https" = "firefox-esr.desktop";
        "x-scheme-handler/news" = "thunderbird.desktop";
        "x-scheme-handler/snews" = "thunderbird.desktop";
        "x-scheme-handler/nntp" = "thunderbird.desktop";
        "x-scheme-handler/feed" = "thunderbird.desktop";
        "application/rss+xml" = "thunderbird.desktop";
        "application/x-extension-rss" = "thunderbird.desktop";
        "x-scheme-handler/webcal" = "thunderbird.desktop";
        "x-scheme-handler/webcals" = "thunderbird.desktop";
        "text/calendar" = "thunderbird.desktop";
        "application/x-extension-ics" = "thunderbird.desktop";
      };
    };

    # Workaround for: https://github.com/nix-community/home-manager/pull/9030
    configFile = {
      "aerc/binds.conf" = {
        target = "aerc/binds.conf"; # I can't make this work without this.
        text = lib.strings.concatStrings [
          (builtins.readFile ./aerc/default-binds.conf)
          ''
            [messages]
            d = :read<Enter>:mv Trash<Enter>

            [messages:folder=Trash]
            d = :delete-message<Enter>
          ''
        ];
      };
      "tlrc/config.toml" = {
        target = "tlrc/config.toml";
        text = ''
          [cache]
          auto_update = false
        '';
      };
    };
  };

  services = {
    gpg-agent = {
      enable = true;
      enableSshSupport = true;
      pinentry.package = pkgs.pinentry-qt;
    };

    darkman = {
      enable = !isWSL;
      settings = {
        lat = 63.8;
        lng = 20.3;
      };
      scripts = {
        gtk-theme = ''
          if [ "$1" = "dark" ]; then
            ${pkgs.dconf}/bin/dconf write \
                /org/gnome/desktop/interface/color-scheme "'prefer-dark'"
          else
            ${pkgs.dconf}/bin/dconf write \
                /org/gnome/desktop/interface/color-scheme "'prefer-light'"
          fi
        '';
      };
    };
  };

  wayland.windowManager.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    # TODO: Investigate whether an issue was ever opened
    # https://discourse.nixos.org/t/services-xserver-xkb-extralayouts-doesnt-seem-to-be-compatible-with-sway/46128/4
    checkConfig = false;
    config = {
      modifier = "Mod4";
      terminal = "ghostty";
      input."*" = {
        xkb_layout = "se-colemak-dhk";
      };

      input."type:touchpad" = {
        natural_scroll = "enabled";
        tap = "enabled";
      };
      input."type:pointer" = {
        accel_profile = "flat";
        pointer_accel = "0.1";
      };

      output.HDMI-A-1.mode = "1920x1080@144Hz";

      assigns = {
        "1: html" = [
          { app_id = "librewolf"; }
          { app_id = "org.qutebrowser.qutebrowser"; }
        ];
        "2: mail" = [ { app_id = "thunderbird"; } ];
        "4: anki" = [ { app_id = "anki"; } ];
        "6: steam" = [ { class = "steam"; } ];
        "7: talk" = [ { app_id = "vesktop"; } ];
        "10: pass" = [ { app_id = "org.keepassxc.KeePassXC"; } ];
      };

      startup = [
        { command = "qutebrowser"; }
        { command = "thunderbird"; }
        { command = "exec swaymsg 'workspace 3: code; exec ghostty'"; }
        { command = "anki"; }
        { command = "keepassxc"; }
        { command = "steam"; }
        { command = "vesktop"; }
      ];

      keybindings = lib.mkOptionDefault {
        "XF86AudioRaiseVolume" = "exec pactl set-sink-volume @DEFAULT_SINK@ +5%";
        "XF86AudioLowerVolume" = "exec pactl set-sink-volume @DEFAULT_SINK@ -5%";
        "XF86AudioMute" = "exec pactl set-sink-mute @DEFAULT_SINK@ toggle";
        "XF86AudioMicMute" = "exec pactl set-source-mute @DEFAULT_SOURCE@ toggle";
        "XF86MonBrightnessDown" = "exec brightnessctl set 5%-";
        "XF86MonBrightnessUp" = "exec brightnessctl set 5%+";
        "XF86AudioPlay" = "exec playerctl play-pause";
        "XF86AudioPause" = "exec playerctl play-pause";
        "XF86AudioNext" = "exec playerctl next";
        "XF86AudioPrev" = "exec playerctl previous";
        "XF86AudioStop" = "exec playerctl stop";
      };
    };
    extraConfig = if isNvidiaGPU then "output eDP-1 disable" else "";
    extraOptions = if isNvidiaGPU then [ "--unsupported-gpu" ] else [ ];
  };

  systemd.user.services.cpp-mount = {
    Unit = {
      Description = "Copyparty rclone setup";
      After = [ "network-online.target" ];
    };
    Service = {
      Type = "notify";
      ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p %h/cpp";
      ExecStart = "${pkgs.rclone}/bin/rclone mount --vfs-cache-mode writes --dir-cache-time 5s nilssrv-dav: \"%h/cpp\"";
      ExecStop = "/run/wrappers/bin/fusermount -u %h/cpp/%i";
    };
    Install.WantedBy = [ "default.target" ];
  };

  home = {
    packages =
      with pkgs;
      [
        lazygit
        tlrc
        tree
        fastfetch
        ripgrep
        fd
        htop
        tokei
        poop
        file
        jq
        busybox
        less
        wget
        libsecret
        rclone
        playerctl
        brightnessctl
        viu
      ]
      ++ (lib.optionals (!isWSL) [
        wl-clipboard
        firefox-esr
        thunderbird-esr
        libreoffice-stable
        hunspell
        hunspellDicts.en_GB-large
        hunspellDicts.sv_SE
        vlc
      ])
      ++ (lib.optionals isNvidiaGPU [
        prismlauncher
      ]);

    username = "nilsj";
    homeDirectory = "/home/nilsj";

    # You do not need to change this if you're reading this in the future.
    # Don't ever change this after the first build.  Don't ask questions.
    stateVersion = "25.05";
  };
}
