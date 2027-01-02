function ide -d "Open a tmux/herdr IDE layout with neovim, claude, and two terminals"
    set -l original_dir (pwd)
    set -l nvim_args

    # If a single directory argument is given, cd into it
    # so that nvim's "Find files" (<leader><space>) 
    # only searches within the target directory, 
    # not the directory where this function was invoked.
    if test (count $argv) -eq 1; and test -d $argv[1]
        cd $argv[1]
        # By explicitly passing "." even though it's the current directory,
        # Snacks Explorer will automatically open the file tree side panel 
        # when launching Neovim.
        set nvim_args .
    else
        set nvim_args $argv
    end

    # On a wide window, the top row fits two claude panes next to nvim
    # (60% / 20% / 20%); otherwise it stays nvim + a single claude (80% / 20%).
    set -l wide_threshold 280

    # If inside tmux with a single pane, create the IDE layout
    if set -q TMUX
        set -l panes (tmux display-message -p '#{window_panes}')
        if test $panes -eq 1
            set -l width (tmux display-message -p '#{window_width}')

            # Split and create bottom pane
            tmux split-window -v -l 25%

            # Split and create bottom-right pane
            tmux split-window -h -l 50%

            # Move back to the top pane
            tmux select-pane -U

            if test $width -ge $wide_threshold
                # Split off 40% of the top row, then halve it into two claude panes
                set -l develop (tmux split-window -h -l 40% -d -P -F '#{pane_id}' "clear && claude")
                set -l review (tmux split-window -h -t $develop -l 50% -d -P -F '#{pane_id}' "clear && claude")

                # Name the panes only in this layout, to tell the two claude panes apart
                tmux select-pane -T nvim
                tmux select-pane -t $develop -T develop
                tmux select-pane -t $review -T review
            else
                # Split and top-right pane for claude
                tmux split-window -h -l 20% -d "clear && claude"
            end
        end

        # If inside herdr with a single pane, create the same layout via its CLI.
        # Note: herdr's --ratio is the share kept by the existing pane,
        # so tmux's -l 25% / 50% / 20% map to --ratio 0.75 / 0.5 / 0.8.
        # --no-focus keeps focus on the original pane, where nvim launches.
    else if set -q HERDR_PANE_ID
        set -l layout (herdr pane layout --current)
        set -l panes (echo $layout | jq '.result.layout.panes | length')
        if test $panes -eq 1
            set -l width (echo $layout | jq '.result.layout.area.width')

            # Split and create bottom pane
            set -l bottom (herdr pane split --current --direction down --ratio 0.75 \
                --cwd (pwd) --no-focus | jq -r '.result.pane.pane_id')

            # Split and create bottom-right pane
            herdr pane split --pane $bottom --direction right --ratio 0.5 \
                --cwd (pwd) --no-focus >/dev/null

            # Split and top-right pane(s) for claude
            # (split cannot spawn a command, so run claude in the new pane's shell)
            if test $width -ge $wide_threshold
                set -l develop (herdr pane split --current --direction right --ratio 0.6 \
                    --cwd (pwd) --no-focus | jq -r '.result.pane.pane_id')
                set -l review (herdr pane split --pane $develop --direction right --ratio 0.5 \
                    --cwd (pwd) --no-focus | jq -r '.result.pane.pane_id')
                herdr pane run $develop 'clear && claude' >/dev/null
                herdr pane run $review 'clear && claude' >/dev/null

                # Name the panes only in this layout, to tell the two claude panes apart
                herdr pane rename $HERDR_PANE_ID nvim >/dev/null
                herdr pane rename $develop develop >/dev/null
                herdr pane rename $review review >/dev/null
            else
                set -l claude_pane (herdr pane split --current --direction right --ratio 0.8 \
                    --cwd (pwd) --no-focus | jq -r '.result.pane.pane_id')
                herdr pane run $claude_pane 'clear && claude' >/dev/null
            end
        end
    end

    # Launch neovim
    nvim $nvim_args

    # Always restore the original directory
    cd $original_dir
end
