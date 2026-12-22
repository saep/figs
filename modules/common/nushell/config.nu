let keybindings = [
  {
    name: "cut to end"
    modifier: control
    keycode: char_k
    mode: [emacs, vi_insert]
    event: {
      edit: CutToEnd
    }
  }
  {
    name: "unfreeze job"
    modifier: control
    keycode: char_z
    mode: [emacs, vi_insert]
    event: {
      send: ExecuteHostCommand
      cmd: "job unfreeze"
    }
  }
  {
    name: fuzzy_history
    modifier: control
    keycode: char_r
    mode: [emacs, vi_normal, vi_insert]
    event: [
      {
        send: ExecuteHostCommand
        cmd: "do {
          commandline edit --replace (
            history
            | where exit_status == 0
            | get command
            | reverse
            | uniq
            | str join (char -i 0)
            | fzf --scheme=history
                --read0
                --layout=reverse
                --height=40%
                --bind 'ctrl-/:change-preview-window(right,70%|right)'
                -q (commandline)
            | decode utf-8
            | str trim
          )
        }"
      }
    ]
  }
  {
    name: fuzzy_directory
    modifier: alt
    keycode: char_c
    mode: [emacs, vi_normal, vi_insert]
    event: [
      {
        send: ExecuteHostCommand
        cmd: "
          let fzf_alt_c_command = \$\"($env.FZF_ALT_C_COMMAND) | fzf ($env.FZF_ALT_C_OPTS)\";
          let result = nu -c $fzf_alt_c_command;
          cd $result;
        "
      }
    ]
  }
  {
    name: fuzzy_file
    modifier: control
    keycode: char_t
    mode: [emacs, vi_normal, vi_insert]
    event: [
      {
        send: ExecuteHostCommand
        cmd: "
          let fzf_ctrl_t_command = \$\"($env.FZF_CTRL_T_COMMAND) | fzf ($env.FZF_CTRL_T_OPTS)\";
          let result = nu -c $fzf_ctrl_t_command;
          commandline edit --insert $result
        "
      }
    ]
  }
  {
   name: lazygit
   modifier: alt
   keycode: char_g
   mode: [emacs, vi_normal, vi_insert]
   event: [
      {
        send: ExecuteHostCommand
        cmd: "lazygit"
      }
    ]
  }
  {
    name: insert_current_date
    modifier: alt
    keycode: char_t
    mode: [emacs, vi_normal, vi_insert]
    event: {
      send: executehostcommand
      cmd: "commandline edit --insert (date now | format date '%Y-%m-%d')"
    }
  }
]

$env.config = {
  show_banner: false,
  edit_mode: vi,
  history: {
    file_format: 'sqlite',
    max_size: 1000000,
  },
  datetime_format: {
    table: "%Y-%m-%d %H:%M:%S%:z",
    normal: "%Y-%m-%d %H:%M:%S%:z",
  },
}

$env.config.keybindings = ($env.config.keybindings | append $keybindings)


# Add today's date in front of the given file name or return the current date
# as a string when no file name is given.
def today [file_name?: string] {
  let date_str: string = (date now | format date "%Y-%m-%d")
  match $file_name {
    null => $date_str
    _ => { $date_str + "_" + $file_name }
  }
}

def --wrapped e [...args] { ^$env.EDITOR ...$args }
