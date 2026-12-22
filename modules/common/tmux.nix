{
  flake.modules.homeManager.common = {
    programs.tmux = {
      enable = true;
      clock24 = true;
      prefix = "M-r";
      terminal = "screen-256color";
      keyMode = "vi";
      baseIndex = 1;
      extraConfig = ''
        # baseIndex above already emits both base-index and pane-base-index;
        # renumber-windows has no home-manager option at all.
        set -g renumber-windows on

        # truecolour through tmux: without Tc the pane colours get quantized to whatever the
        # attached client's terminfo advertises - screen/tmux-256color entries do not claim RGB
        set -as terminal-overrides ',*:Tc'

        # window title
        set-option -g set-titles on
        # window number,program name,active (or not)
        set-option -g set-titles-string '#S:#I.#P #W'
        set-window-option -g automatic-rename on 

        # status bar
        set-option -g status-justify right
        set-option -g status-style bg=default,fg=default
        set-option -g status-interval 5
        set-option -g status-left-length 30
        set-option -g status-left '#[fg=magenta]» #[fg=blue]#T#[default]'
        set-option -g status-right "#[fg=cyan]»» #[fg=blue,bold] #S"
        set-option -g visual-activity on
        set-window-option -g monitor-activity on
        # clock
        set-window-option -g clock-mode-colour cyan

        # vi like movement
        bind-key -r j select-pane -D
        bind-key -r k select-pane -U
        bind-key -r h select-pane -L
        bind-key -r l select-pane -R
      '';
    };
  };
}
