#!/usr/bin/env bash
client="$1"
pids=" $(pgrep -f 'ccmux picker --persistent' | tr '\n' ' ') "
target=""
while read -r pane ppid; do
  for child in $(pgrep -P "$ppid"; echo "$ppid"); do
    case "$pids" in *" $child "*) target="$pane"; break 2 ;; esac
  done
done < <(tmux list-panes -a -F '#{pane_id} #{pane_pid}')
if [ -n "$target" ]; then
  tmux switch-client -c "$client" -t "$target"
else
  tmux new-window -n ccmux "ccmux picker --persistent --preview"
fi
