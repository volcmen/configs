function ll --wraps eza --description 'long listing with git status'
    if command -q eza
        eza --icons --long --git $argv
    else
        command ls -l $argv
    end
end
