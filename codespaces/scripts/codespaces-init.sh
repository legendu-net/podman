#!/usr/bin/env bash
set -u

if ! icon data; then
    echo "Warning: 'icon data' failed; continuing with existing config data if any." >&2
fi

nvim_configured=false
for tool in git jj fish nvim zellij; do
    if icon "$tool" -c; then
        if [[ "$tool" == "nvim" ]]; then
            nvim_configured=true
        fi
    else
        echo "Warning: 'icon $tool -c' failed." >&2
    fi
done

log_dir="${XDG_STATE_HOME:-$HOME/.local/state}/codespaces-init"
mkdir -p "$log_dir"
started_logs=()

if [[ "$nvim_configured" == true ]] || [[ -f "$HOME/.config/nvim/init.lua" ]]; then
    nohup setsid nvim --headless '+Lazy! install' +qa >"$log_dir/nvim-lazy-install.log" 2>&1 </dev/null &
    started_logs+=("$log_dir/nvim-lazy-install.log")
fi

if ! command -v claude >/dev/null 2>&1 && [[ ! -x "$HOME/.local/bin/claude" ]]; then
    nohup setsid bash -c 'set -o pipefail; curl -fsSL https://claude.ai/install.sh | bash' >"$log_dir/claude-install.log" 2>&1 </dev/null &
    started_logs+=("$log_dir/claude-install.log")
fi

if ((${#started_logs[@]} > 0)); then
    echo "Codespaces initialization started; background logs: ${started_logs[*]}"
else
    echo "Codespaces initialization complete."
fi
