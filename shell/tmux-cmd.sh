# Tell tmux which command runs in this pane (pane option @cmd), so scripts such as
# run_aster get their own tab icon instead of their interpreter's (bash, python3).
# Source from ~/.bashrc (bash >= 4.4) or ~/.zshrc:  . ~/.config/tmux/shell/tmux-cmd.sh
[ -n "$TMUX" ] || return 0

# First real command word of a command line: skips VAR=value and common wrappers.
__tmux_cmd_set() {
    local word words
    if [ -n "$ZSH_VERSION" ]; then words=(${(z)1}); else read -r -a words <<< "$1"; fi
    for word in "${words[@]}"; do
        case $word in *=* | nohup | time | nice | env | exec | command) continue ;; esac
        tmux set -p -t "$TMUX_PANE" @cmd "${word##*/}" 2>/dev/null
        return 0
    done
}
__tmux_cmd_clear() { tmux set -pu -t "$TMUX_PANE" @cmd 2>/dev/null; }

if [ -n "$ZSH_VERSION" ]; then
    autoload -Uz add-zsh-hook
    add-zsh-hook preexec __tmux_cmd_set
    add-zsh-hook precmd __tmux_cmd_clear
elif [ "${BASH_VERSINFO[0]:-0}" -gt 4 ] || { [ "${BASH_VERSINFO[0]:-0}" -eq 4 ] && [ "${BASH_VERSINFO[1]}" -ge 4 ]; }; then
    # PS0 runs once per command line, just before it executes (bash >= 4.4)
    PS0='$(__tmux_cmd_set "$(HISTTIMEFORMAT= history 1 | sed "s/^ *[0-9]* *//")")'"${PS0-}"
    PROMPT_COMMAND="__tmux_cmd_clear${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
fi
