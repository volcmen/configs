function ls --wraps eza
    if command -q eza
        eza --icons $argv
    else
        command ls $argv
    end
end
