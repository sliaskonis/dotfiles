#!/usr/bin/env fish
# Installs the fish plugins and sets the prompt style. install.sh runs it;
# safe to run again. Your own config.fish and any other plugins are left alone.
#   fisher     plugin manager (fisher list / fisher update)
#   fzf.fish   Ctrl+R history search, Ctrl+Alt+F file search, and more
#   tide       the prompt (change its look with: tide configure)

set plugins jorgebucaran/fisher patrickf1/fzf.fish ilancosman/tide@v6

if not functions -q fisher
    curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source
end

set tide_was_installed no
contains -- ilancosman/tide@v6 $_fisher_plugins; and set tide_was_installed yes

for plugin in $plugins
    contains -- $plugin $_fisher_plugins; or fisher install $plugin
end

# Prompt style: lean, two lines (folder and git branch, then ❯). Only set when
# tide is first installed, so your own "tide configure" choices are kept.
if test $tide_was_installed = no
    tide configure --auto --style=Lean --prompt_colors='16 colors' --show_time=No \
        --lean_prompt_height='Two lines' --prompt_connection=Disconnected \
        --prompt_spacing=Compact --icons='Few icons' --transient=No >/dev/null
end
