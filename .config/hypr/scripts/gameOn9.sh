windowId=""
ids=()

remove_id() {
  local target="$1"
  local updated=()
  local item

  for item in "${ids[@]}"; do
    if [[ "$item" != "$target" ]]; then
      updated+=("$item")
    fi
  done

  ids=("${updated[@]}")
}

handle() {
  case $1 in
  openwindow*,9,*)
    windowId="${1#*>>}"        # remove 'openwindow>>'
    windowId="${windowId%%,*}" # remove everything after first comma
    if [[ "${#ids[@]}" -eq 0 ]]; then
      hyprctl dispatch 'hl.dsp.window.move({ workspace = "2", follow = false, window = "class:zen" })'
    fi
    ids+=("$windowId")
    ;;
  closewindow*)
    closedId="${1#*>>}"
    closedId="${closedId%%,*}"
    previousCount="${#ids[@]}"
    remove_id "$closedId"
    # only when this close removed the last tracked window
    if [[ "$previousCount" -gt 0 && "${#ids[@]}" -eq 0 ]]; then
      hyprctl dispatch 'hl.dsp.window.move({ workspace = "1", window = "class:zen" })'
    fi
    ;;
  esac
}

socat -U - UNIX-CONNECT:"$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" | while read -r line; do
  handle "$line"
done