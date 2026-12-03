function cat --wraps bat
    if command -q bat
        bat --plain $argv
    else
        command cat $argv
    end
end
