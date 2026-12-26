function mux-panes --description "List panes of the current window with their geometry"
    # Never print pane contents, titles, cwd or argv: any of them may hold credentials.
    # x/y/width/height are in character cells, origin at the top-left of the window.
    set -l header (string join \t pane_id x y width height focused command)
    set -l rows
    if set -q TMUX
        echo "mux: tmux"
        set rows (tmux list-panes -F '#{pane_id}	#{pane_left}	#{pane_top}	#{pane_width}	#{pane_height}	#{?pane_active,*,-}	#{?pane_current_command,#{pane_current_command},-}'); or return 1
    else if set -q HERDR_PANE_ID
        echo "mux: herdr"
        # Capture first: a pipeline's status is jq's, which would hide a herdr failure.
        set -l layout (herdr pane layout --current); or return 1
        set -l geoms (printf '%s\n' $layout | jq -r '
            .result.layout.panes[]
            | [.pane_id, .rect.x, .rect.y, .rect.width, .rect.height, (if .focused then "*" else "-" end)]
            | @tsv'); or return 1
        for geom in $geoms
            set -l id (string split \t $geom)[1]
            # Keep process names only; argv and cmdline are dropped inside jq.
            set -l cmd (herdr pane process-info --pane $id | jq -r '
                [.result.process_info.foreground_processes[]?.name] | unique | join(",")')
            # column collapses empty fields, so never leave the last one blank.
            test -n "$cmd"; or set cmd -
            set -a rows (printf '%s\t%s' $geom $cmd)
        end
    else
        echo "mux-panes: not inside tmux or herdr" >&2
        return 1
    end
    # Raw tabs misalign in narrow panes, so pad the columns with spaces.
    printf '%s\n' $header $rows | column -t -s \t
end
