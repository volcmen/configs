# Abbreviations expand as you type, so history keeps the real command.
status is-interactive; or return

abbr -a nv nvim
abbr -a lg lazygit
abbr -a clauded 'claude --dangerously-skip-permissions'

# zoxide runs as `cd`/`cdi`; keep the old z/zi muscle memory.
abbr -a z cd
abbr -a zi cdi

# Typed `find` becomes fd; scripts and pasted commands still get GNU find.
abbr -a find fd

# Bash-style history expansion: !! = last command, !$ = its last argument.
function __abbr_last_cmd
    printf '%s\n' $history[1]
end
function __abbr_last_arg
    set -l words (string split --right --max 1 -- ' ' $history[1])
    printf '%s\n' $words[-1]
end
abbr -a !! --position anywhere --function __abbr_last_cmd
abbr -a '!$' --position anywhere --function __abbr_last_arg
