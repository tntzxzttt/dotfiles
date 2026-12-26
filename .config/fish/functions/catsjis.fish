function catsjis --description "Print cp932-encoded files as UTF-8"
    if test (count $argv) -eq 0
        echo "Usage: catsjis <file>..." >&2
        return 1
    end

    set -l failed 0
    for file in $argv
        # iconv exits 0 and prints nothing for a directory, so each case is
        # rejected here instead of being passed through.
        if not test -e "$file"
            echo "catsjis: $file: no such file" >&2
            set failed 1
        else if test -d "$file"
            echo "catsjis: $file: is a directory" >&2
            set failed 1
        else if not test -r "$file"
            echo "catsjis: $file: permission denied" >&2
            set failed 1
        else
            iconv -f cp932 -t utf-8 -- "$file"; or set failed 1
        end
    end

    return $failed
end
