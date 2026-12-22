{
  flake.modules.homeManager.common = { pkgs, ... }: {
    home.shellAliases = {
      g = "git";
    };
    programs = {
      git = {
        enable = true;
        signing.format = "ssh";
        settings = {
          user = {
            name = "Sebastian Witte";
          };
          alias =
            let
              detectBaseFn = ''
                detect_base() {
                  current=$(git branch --show-current)
                  base=""
                  for b in develop main master; do
                    if git show-ref --verify --quiet "refs/heads/$b"; then
                      base="$b"
                      break
                    fi
                  done

                  if [ -n "$base" ] && [ "$current" != "$base" ]; then
                    git merge-base "$base" HEAD
                  elif [ -n "$base" ] && git show-ref --verify --quiet "refs/remotes/origin/$base"; then
                    echo "origin/$base"
                  elif git rev-parse --verify --quiet "@{u}" >/dev/null; then
                    echo "@{u}"
                  fi
                }
              '';
            in
            {
              br = "branch";
              cb = "switch -c";
              st = "status";
              fa = "fetch --all";
              fo = "fetch origin";
              fu = "fetch uptream";
              pf = "push --force-with-lease";
              rod = "!git fetch origin && git rebase origin/develop";
              rom = "!git fetch origin && git rebase origin/main";
              rum = "!git fetch upstream && git rebase upstream/main";
              fixup = ''
                !f() {
                        ${detectBaseFn}
                        target=$(detect_base)
                        if [ -n "$target" ]; then
                          range="$target..HEAD"
                        else
                          range="-n 50"
                        fi

                        commits=$(git log $range --oneline --no-decorate --color=always \
                          --invert-grep --grep='^fixup!' --grep='^squash!')

                        if [ -z "$commits" ]; then
                          echo "No unpushed or branch-local commits found to fix up."
                          return 1
                        fi

                        commit=$(printf "%s\n" "$commits" | \
                          ${pkgs.fzf}/bin/fzf --ansi --no-sort --reverse \
                              --preview 'git show --color=always {1}' \
                              --preview-window 'right:60%:wrap' | \
                          ${pkgs.gawk}/bin/awk '{print $1}')
                        [ -n "$commit" ] && git commit --fixup "$commit" "$@"
                      }; f'';

              # Interactive rebase onto the detected base (autosquashes fixup! commits automatically)
              rbi = ''
                !f() {
                        ${detectBaseFn}
                        target=$(detect_base)
                        if [ -z "$target" ]; then
                          echo "Could not determine base branch or upstream."
                          return 1
                        fi
                        git rebase -i --autosquash "$target" "$@"
                      }; f'';
            };
          difftool = {
            prompt = false;
          };
          rerere = {
            enabled = true;
          };
          core = {
            autocrlf = "input";
          };
          init = {
            defaultBranch = "develop";
          };
          rebase = {
            autoStash = true;
            autosquash = true;
            updateRefs = true;
          };
          merge = {
            conflictstyle = "diff3";
          };
          pull = {
            rebase = true;
          };
          push = {
            default = "simple";
          };
          branch = {
            sort = "-committerdate";
          };
          column = {
            ui = "auto";
          };
          github = {
            user = "saep";
          };
        };
        ignores = [
          # vim temporary files
          "*.swp"
          "*.swo"
          "*~"
          ".netrwhist"

          # jujutsu
          ".jj/"

          # Haskell
          ".stack-work/"
          "dist/"
          "dist-newstyle/"
          "cabal.project.local*"

          # intellij
          ".idea/"
          "*.iml"

          # eclipse
          ".classpath"
          ".project"
          ".settings/"
          ".factorypath"

          # Java
          "target/"

          # custom shell variables
          ".envrc"
          ".env"
          ".direnv/"

          "tags"
        ];
      };

      gitui.enable = true;
    };
  };
}
