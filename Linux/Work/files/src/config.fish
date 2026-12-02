# ~/.config/fish/config.fish, work machine. Derived from the personal one
# (Common/fish/config.fish) minus the personal tooling: no mcfly/mise, no
# todo/pulumi/aws environment, no DOCKER_CONTENT_TRUST override (fleet
# inventories docker usage; the personal machines' opt-out stays home), and no
# thefynx/`fynx` build. ~/.local/bin stays on PATH outside the interactive
# guard because the aur-sleuth and aurguard binaries land there.

if test -d $HOME/.cargo/bin
    fish_add_path --global $HOME/.cargo/bin
end

if status is-interactive
    # ---- environment ----
    set -gx EDITOR nvim

    # ---- navigation ----
    alias .. 'cd ..'
    alias ... 'cd ../..'
    alias .... 'cd ../../..'

    # ---- git (abbr expands inline before running) ----
    abbr -a gc 'git commit -v'

    # ---- grep colors ----
    alias grep 'grep --color=auto'
    alias fgrep 'fgrep --color=auto'
    alias egrep 'egrep --color=auto'

    # ---- nvim (stock Omarchy config unless the pinned setup is adopted) ----
    alias v nvim
    alias vi nvim
    alias vim nvim
    alias ni nvim

    # ---- eza (ls function lives in functions/ls.fish) ----
    alias ll 'ls -lh --git'
    alias la 'ls -lbah --git'

    # ---- misc ----
    alias reload 'exec fish -l'
    alias week 'date +%V'
    alias untar 'tar -xvf'
    alias wget 'wget -c'

    # ---- prompt ----
    command -q starship; and source (starship init fish --print-full-init | psub)

    # ---- vscode shell integration ----
    test "$TERM_PROGRAM" = vscode; and . (code --locate-shell-integration-path fish)
end

# aur-sleuth and aurguard install to ~/.local/bin; scripts and `fish -c` need
# them on PATH too.
set PATH $PATH $HOME/.local/bin
