# anyenv
fish_add_path --path $HOME/.anyenv/bin
eval "$(anyenv init - fish)"

if status is-interactive
    # Enable Starship
    starship init fish | source

    # WARNINGS: This direnv setup must be placed at the end of this file.
    # Refer to https://direnv.net/docs/hook.html#fish.
    direnv hook fish | source
end
