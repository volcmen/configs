# Yazi wrapper: cd into the directory you were in when you quit yazi.
# https://yazi-rs.github.io/docs/quick-start#shell-wrapper
function y --wraps yazi --description 'yazi, cd on exit'
    set -l tmp (mktemp -t "yazi-cwd.XXXXXX")
    command yazi $argv --cwd-file="$tmp"
    if read -z cwd <"$tmp"; and test "$cwd" != "$PWD"; and test -d "$cwd"
        builtin cd -- "$cwd"
    end
    command rm -f -- "$tmp"
end
