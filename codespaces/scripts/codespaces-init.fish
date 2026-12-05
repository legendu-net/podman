#!/usr/bin/env fish

if not icon data
    echo "Warning: 'icon data' failed; continuing with existing config data if any." >&2
end

set -l nvim_configured false
for tool in git jj fish nvim zellij
    if icon $tool -c
        if test "$tool" = nvim
            set nvim_configured true
        end
    else
        echo "Warning: 'icon $tool -c' failed." >&2
    end
end

set -l state_home "$HOME/.local/state"
if set -q XDG_STATE_HOME; and test -n "$XDG_STATE_HOME"
    set state_home "$XDG_STATE_HOME"
end
set -l log_dir "$state_home/codespaces-init"
mkdir -p "$log_dir"

if test "$nvim_configured" = true; or test -f "$HOME/.config/nvim/init.lua"
    set -l nvim_log "$log_dir/nvim-lazy-install.log"
    nohup setsid nvim --headless '+Lazy! install' +qa >"$nvim_log" 2>&1 </dev/null &
    disown 2>/dev/null; or true
    echo "Codespaces initialization started; background log: $nvim_log"
else
    echo "Codespaces initialization complete."
end
