function tree --wraps eza
    if command -q eza
        eza --icons --tree $argv
    else
        command tree $argv
    end
end
