{
  config,
  pkgs,
  lib,
  ...
}:

{
  home = {
    preferXdgDirectories = true;

    sessionVariables = {
      VI_MODE_SET_CURSOR = "true";
      XDG_CONFIG_HOME = config.xdg.configHome;
      XDG_DATA_HOME = config.xdg.dataHome;
      XDG_CACHE_HOME = config.xdg.cacheHome;
      PATH = "$HOME/go/bin:$HOME/.cargo/bin:$HOME/.bun/bin:$PATH";
      DOCKER_HOST = "unix://$(podman machine inspect --format '{{ .ConnectionInfo.PodmanSocket.Path }}' 2>/dev/null || true)";
      PYTHON_HISTORY = "${config.xdg.dataHome}/python/history";
      GOENV = "${config.xdg.configHome}/go/env";
      GOPATH = "${config.xdg.dataHome}/go";
      GOCACHE = "${config.xdg.cacheHome}/go-build";
      # PKG_CONFIG_PATH = "${pkgs.icu78.dev}/lib/pkgconfig:${pkgs.openssl_oqs.dev}/lib/pkgconfig";
      # POSTGRES_CONFIGURE_OPTIONS = "--with-uuid=e2fs --with-openssl --with-zlib --with-libraries=${pkgs.openssl_oqs.out}/lib --with-includes=${pkgs.openssl_oqs.dev}/include";
      POSTGRES_SKIP_INITDB = "true";
      PITCHFORK_WEB_PORT = "19876";
      ZLE_RPROMPT_INDENT = "0";
      # NOTE: this will break ssh if bitwarden-ssh-agent isn't running
      # SSH_AUTH_SOCK = "$HOME/.bitwarden-ssh-agent.sock";
    };
  };

  # Garbage collect the Nix store
  nix.gc = {
    automatic = true;
    # Change how often the garbage collector runs (default: weekly)
    # frequency = "monthly";
  };

  xdg.enable = true;

  programs.zsh = {
    enable = true;
    shellAliases = {
      update = "sh -c \"cd $HOME/Workspace/nix && git add . && sudo nix run\"";
      source_env = "export __HM_SESS_VARS_SOURCED= && source /nix/var/nix/profiles/system/etc/profiles/per-user/jimmy/etc/profile.d/hm-session-vars.sh";
      src = "cd ~/Workspace";
      ls = "ls -G --color=auto";
      m = "mise";
      mr = "mise run";
    };
    oh-my-zsh = {
      enable = true;
      plugins = [
        "git"
        "vi-mode"
        "extract"
        "safe-paste"
        "tmux"
      ];
    };
    plugins = [
      {
        name = "zsh-async";
        file = "async.zsh";
        src = pkgs.fetchFromGitHub {
          owner = "mafredri";
          repo = "zsh-async";
          rev = "v1.8.6";
          sha256 = "sha256-Js/9vGGAEqcPmQSsumzLfkfwljaFWHJ9sMWOgWDi0NI=";
        };
      }
      {
        name = "powerlevel10k";
        src = pkgs.zsh-powerlevel10k;
        file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
      }
      {
        name = "powerlevel10k-config";
        src = lib.cleanSource ../../files;
        file = "p10k.zsh";
      }
    ];
    syntaxHighlighting = {
      enable = true;
    };
    initContent = ''
      # TODO: switch to managing pitchfork within nix
      eval "$(pitchfork activate zsh)"
    '';
    dotDir = "${config.xdg.configHome}/zsh";
  };

  programs.tmux = {
    enable = true;
    plugins = with pkgs.tmuxPlugins; [
      # vim-tmux-navigator
      sensible
      # yank
      {
        plugin = power-theme;
        extraConfig = ''
          set -g @tmux_power_theme '#8FAEF9'
          set -g default-terminal "tmux-256color"
          set -ag terminal-overrides ",$TERM:RGB"
        '';
      }
    ];
    baseIndex = 1;
    mouse = true;
    historyLimit = 50000;
    keyMode = "vi";
    shell = "$SHELL";
    extraConfig = ''
      bind-key h select-pane -L
      bind-key j select-pane -D
      bind-key k select-pane -U
      bind-key l select-pane -R
      set -g default-command $SHELL
    '';
  };

  # programs.zellij = {
  #   enable = true;
  #   enableZshIntegration = true;
  #   attachExistingSession = true;
  #   exitShellOnExit = true;
  # };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = config.me.fullname;
        email = config.me.email;
      };
      pull.rebase = true;
      rebase.autoStash = true;
      rebase.autosquash = true;
      rerere.enabled = true;
      init.defaultBranch = "main";
    };
    lfs = {
      enable = true;
    };
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;
    withRuby = false;
    withPython3 = false;
  };

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
    config.global = {
      # Make direnv messages less verbose
      hide_env_diff = true;
    };
  };

  programs.atuin = {
    enable = true;
    enableZshIntegration = true;
    flags = [ "--disable-up-arrow" ];
    # settings = {
    # keymap_mode = "vim";
    # enter_accept = true;
    # };
  };

  programs.ghostty = {
    enable = true;
    package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin null;
    settings = {
      font-family = "Hack Nerd Font Mono";
      font-size = 20;
      theme = "Catppuccin Mocha";
      keybind = [
        "super+t=text:\\x02c"
        "super+w=text:\\x02&"
        "super+d=text:\\x02%"
        "super+shift+d=text:\\x02\""
        "super+digit_1=text:\\x021"
        "super+digit_2=text:\\x022"
        "super+digit_3=text:\\x023"
        "super+digit_4=text:\\x024"
        "super+digit_5=text:\\x025"
        "super+digit_6=text:\\x026"
        "super+digit_7=text:\\x027"
        "super+digit_8=text:\\x028"
        "super+digit_9=text:\\x029"
        "ctrl+h=text:\\x02h"
        "ctrl+j=text:\\x02j"
        "ctrl+k=text:\\x02k"
        "ctrl+l=text:\\x02l"
        "ctrl+tab=text:\\x02n"
        "ctrl+shift+tab=text:\\x02p"
      ];
    };
  };

  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        name = config.me.fullname;
        email = config.me.email;
      };
      template-aliases = {
        "format_short_change_id(id)" = "id.shortest(4)";
        "format_short_commit_id(id)" = "id.shortest(4)";
        prompt = ''
          separate(" ",
            format_short_change_id_with_change_offset(self),
            if(empty, label("empty", "(empty)"), ""),
            if(description == "", label("description placeholder", "(no description)"), ""),
            if(description.starts_with("wip"), label("wip", "(wip)"), ""),
            if(description.starts_with("todo"), label("todo", "(todo)"), ""),
            if(description.starts_with("vibe"), label("vibe", "(vibe)"), ""),
            if(conflict, label("conflict", "(conflict)"), "")
          )
        '';
      };
      revset-aliases = {
        "closest_bookmark(to)" = "heads(::to & bookmarks())";
      };
      colors = {
        wip = "yellow";
        todo = "blue";
        vibe = "cyan";
        mega = "red";
      };
      ui = {
        default-command = "log";
      };
    };
  };

  programs.readline = {
    enable = true;
    extraConfig = ''
      set editing-mode vi
    '';
  };

  programs.opam = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.k9s = {
    enable = true;
    plugins = {
      toggle-helmrelease = {
        shortCut = "Shift-T";
        confirm = true;
        scopes = [ "helmreleases" ];
        description = "Toggle to suspend or resume a HelmRelease";
        command = "bash";
        background = false;
        args = [
          "-c"
          "suspended=$(kubectl --context $CONTEXT get helmreleases -n $NAMESPACE $NAME -o=custom-columns=TYPE:.spec.suspend | tail -1); verb=$([ $suspended = \"true\" ] && echo \"resume\" || echo \"suspend\"); flux $verb helmrelease --context $CONTEXT -n $NAMESPACE $NAME | less -K"
        ];
      };
      toggle-kustomization = {
        shortCut = "Shift-T";
        confirm = true;
        scopes = [ "kustomizations" ];
        description = "Toggle to suspend or resume a Kustomization";
        command = "bash";
        background = false;
        args = [
          "-c"
          "suspended=$(kubectl --context $CONTEXT get kustomizations -n $NAMESPACE $NAME -o=custom-columns=TYPE:.spec.suspend | tail -1); verb=$([ $suspended = \"true\" ] && echo \"resume\" || echo \"suspend\"); flux $verb kustomization --context $CONTEXT -n $NAMESPACE $NAME | less -K"
        ];
      };
      reconcile-git = {
        shortCut = "Shift-R";
        confirm = false;
        description = "Flux reconcile";
        scopes = [ "gitrepositories" ];
        command = "bash";
        background = false;
        args = [
          "-c"
          "flux reconcile source git --context $CONTEXT -n $NAMESPACE $NAME | less -K"
        ];
      };
      reconcile-hr = {
        shortCut = "Shift-R";
        confirm = false;
        description = "Flux reconcile";
        scopes = [ "helmreleases" ];
        command = "bash";
        background = false;
        args = [
          "-c"
          "flux reconcile helmrelease --context $CONTEXT -n $NAMESPACE $NAME | less -K"
        ];
      };
      reconcile-helm-repo = {
        shortCut = "Shift-Z";
        description = "Flux reconcile";
        scopes = [ "helmrepositories" ];
        command = "bash";
        background = false;
        confirm = false;
        args = [
          "-c"
          "flux reconcile source helm --context $CONTEXT -n $NAMESPACE $NAME | less -K"
        ];
      };
      reconcile-oci-repo = {
        shortCut = "Shift-Z";
        description = "Flux reconcile";
        scopes = [ "ocirepositories" ];
        command = "bash";
        background = false;
        confirm = false;
        args = [
          "-c"
          "flux reconcile source oci --context $CONTEXT -n $NAMESPACE $NAME | less -K"
        ];
      };
      reconcile-ks = {
        shortCut = "Shift-R";
        confirm = false;
        description = "Flux reconcile";
        scopes = [ "kustomizations" ];
        command = "bash";
        background = false;
        args = [
          "-c"
          "flux reconcile kustomization --context $CONTEXT -n $NAMESPACE $NAME | less -K"
        ];
      };
      reconcile-ir = {
        shortCut = "Shift-R";
        confirm = false;
        description = "Flux reconcile";
        scopes = [ "imagerepositories" ];
        command = "sh";
        background = false;
        args = [
          "-c"
          "flux reconcile image repository --context $CONTEXT -n $NAMESPACE $NAME | less -K"
        ];
      };
      reconcile-iua = {
        shortCut = "Shift-R";
        confirm = false;
        description = "Flux reconcile";
        scopes = [ "imageupdateautomations" ];
        command = "sh";
        background = false;
        args = [
          "-c"
          "flux reconcile image update --context $CONTEXT -n $NAMESPACE $NAME | less -K"
        ];
      };
      toggle-rset = {
        shortCut = "Shift-T";
        confirm = false;
        scopes = [ "resourcesets" ];
        description = "Toggle to suspend or resume a ResourceSet";
        command = "bash";
        background = false;
        args = [
          "-c"
          "reconcile=$(kubectl --context $CONTEXT get resourceset -n $NAMESPACE $NAME -o=custom-columns='TYPE:.metadata.annotations.fluxcd\\.controlplane\\.io/reconcile' | tail -1); verb=$([ $reconcile = \"disabled\" ] && echo \"resume\" || echo \"suspend\"); flux-operator $verb rset --kube-context $CONTEXT -n $NAMESPACE $NAME | less -K"
        ];
      };
      toggle-inputprovider = {
        shortCut = "Shift-T";
        confirm = false;
        scopes = [ "resourcesetinputprovider" ];
        description = "Toggle to suspend or resume an InputProvider";
        command = "bash";
        background = false;
        args = [
          "-c"
          "reconcile=$(kubectl --context $CONTEXT get resourcesetinputprovider -n $NAMESPACE $NAME -o=custom-columns='TYPE:.metadata.annotations.fluxcd\\.controlplane\\.io/reconcile' | tail -1); verb=$([ $reconcile = \"disabled\" ] && echo \"resume\" || echo \"suspend\"); flux-operator $verb inputprovider --kube-context $CONTEXT -n $NAMESPACE $NAME | less -K"
        ];
      };
      reconcile-rset = {
        shortCut = "Shift-R";
        confirm = false;
        description = "Flux reconcile";
        scopes = [ "resourcesets" ];
        command = "bash";
        background = false;
        args = [
          "-c"
          "flux-operator reconcile rset --kube-context $CONTEXT -n $NAMESPACE $NAME | less -K"
        ];
      };
      reconcile-inputprovider = {
        shortCut = "Shift-R";
        confirm = false;
        description = "Flux reconcile";
        scopes = [ "resources" ];
        command = "bash";
        background = false;
        args = [
          "-c"
          "flux-operator reconcile inputprovider --kube-context $CONTEXT -n $NAMESPACE $NAME | less -K"
        ];
      };
      reconcile-fluxinstance = {
        shortCut = "Shift-R";
        confirm = false;
        description = "Flux reconcile";
        scopes = [ "fluxinstances" ];
        command = "bash";
        background = false;
        args = [
          "-c"
          "flux-operator reconcile instance --kube-context $CONTEXT -n $NAMESPACE $NAME | less -K"
        ];
      };
      trace = {
        shortCut = "Shift-Q";
        confirm = false;
        description = "Flux trace";
        scopes = [ "all" ];
        command = "bash";
        background = false;
        args = [
          "-c"
          "if [ -n \"$RESOURCE_GROUP\" ]; then api_endpoint=\"/apis/$RESOURCE_GROUP/$RESOURCE_VERSION\"; else api_endpoint=\"/api/$RESOURCE_VERSION\"; fi; api_resource=$(kubectl get --raw \"\${api_endpoint}\" | jq -r \".resources[] | select(.name==\\\"$RESOURCE_NAME\\\")\"); kind=$(echo \${api_resource} | jq -r '.kind'); namespace_arg=$(echo \${api_resource} | jq -r \"if .namespaced == true then \\\"--namespace $NAMESPACE\\\" else \\\"\\\" end\"); [ -n \"$RESOURCE_GROUP\" ] && api_version=$RESOURCE_GROUP/; api_version=\${api_version}$RESOURCE_VERSION; flux trace --context $CONTEXT --kind \${kind} --api-version \${api_version} \${namespace_arg} $NAME |& less -K"
        ];
      };
      get-suspended-helmreleases = {
        shortCut = "Shift-U";
        confirm = false;
        description = "Suspended Helm Releases";
        scopes = [ "helmrelease" ];
        command = "sh";
        background = false;
        args = [
          "-c"
          "kubectl get --context $CONTEXT --all-namespaces helmreleases.helm.toolkit.fluxcd.io -o json | jq -r '.items[] | select(.spec.suspend==true) | [.metadata.namespace,.metadata.name,.spec.suspend] | @tsv' | less -K"
        ];
      };
      get-suspended-kustomizations = {
        shortCut = "Shift-U";
        confirm = false;
        description = "Suspended Kustomizations";
        scopes = [ "kustomizations" ];
        command = "sh";
        background = false;
        args = [
          "-c"
          "kubectl get --context $CONTEXT --all-namespaces kustomizations.kustomize.toolkit.fluxcd.io -o json | jq -r '.items[] | select(.spec.suspend==true) | [.metadata.name,.spec.suspend] | @tsv' | less -K"
        ];
      };
    };
  };

  programs.mise = {
    enable = true;
    enableZshIntegration = true;
    globalConfig = {
      settings = {
        experimental = true;
        age = {
          ssh_identity_files = [ "~/.ssh/id_ed25519" ];
        };
      };
      tools = { };
      env = { };
    };
  };
}
