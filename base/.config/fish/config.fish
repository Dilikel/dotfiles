if status is-interactive
    if set -q YAZI_SUBSHELL
        set -e YAZI_SUBSHELL
        set -g _yazi_entry_pwd "$PWD"

        function _yazi_toggle_back
            if test "$PWD" != "$_yazi_entry_pwd"; and set -q YAZI_ID
                command ya emit-to "$YAZI_ID" cd "$PWD" >/dev/null 2>&1
            end
            commandline -r " exit"
            commandline -f execute
        end

        bind ctrl-o _yazi_toggle_back
    else
        fastfetch
    end

    set -gx EDITOR nvim
    set -gx VISUAL nvim
end
