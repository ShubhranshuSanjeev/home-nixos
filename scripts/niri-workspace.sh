#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════╗
# ║  niri-workspace — fuzzel-based workspace manager         ║
# ╚══════════════════════════════════════════════════════════╝

WORKSPACE_FILE="$HOME/.local/share/niri/workspaces.txt"
mkdir -p "$(dirname "$WORKSPACE_FILE")"
touch "$WORKSPACE_FILE"

ACTION="${1:-switch}"  # switch | move | rename | delete

# Get active workspaces from niri
active=$(niri msg --json workspaces | jq -r '.[] | if .name != null and .name != "" then .name else (.idx | tostring) end')

# Merge: saved names + active workspaces (deduplicated, sorted)
all_workspaces=$(printf "%s\n%s" "$(cat "$WORKSPACE_FILE")" "$active" | grep -v '^$' | sort -u)

case "$ACTION" in
  switch)
    choice=$(echo "$all_workspaces" | fuzzel --dmenu --prompt=" workspace >> " --width=40)
    [ -z "$choice" ] && exit 0

    # Save new name if it doesn't exist
    if ! grep -qxF "$choice" "$WORKSPACE_FILE" 2>/dev/null; then
      echo "$choice" >> "$WORKSPACE_FILE"
    fi

    # Try switching by name first, fall back to index
    if [[ "$choice" =~ ^[0-9]+$ ]]; then
      niri msg action focus-workspace "$choice"
    else
      niri msg action focus-workspace "$choice" 2>/dev/null || \
        notify-send "Workspace" "Created and switched to: $choice"
      niri msg action focus-workspace "$choice"
    fi
    ;;

  move)
    choice=$(echo "$all_workspaces" | fuzzel --dmenu --prompt="󰆿 move to >> " --width=40)
    [ -z "$choice" ] && exit 0

    if ! grep -qxF "$choice" "$WORKSPACE_FILE" 2>/dev/null; then
      echo "$choice" >> "$WORKSPACE_FILE"
    fi

    if [[ "$choice" =~ ^[0-9]+$ ]]; then
      niri msg action move-column-to-workspace "$choice"
    else
      niri msg action move-column-to-workspace "$choice"
    fi
    ;;

  rename)
    current=$(niri msg --json focused-workspace | jq -r 'if .name != null and .name != "" then .name else (.idx | tostring) end')
    new_name=$(echo "" | fuzzel --dmenu --prompt=" rename ($current) >> " --width=40)
    [ -z "$new_name" ] && exit 0

    # Remove old name from saved list
    if [ -f "$WORKSPACE_FILE" ]; then
      sed -i "/^${current}$/d" "$WORKSPACE_FILE"
    fi

    # Save new name
    echo "$new_name" >> "$WORKSPACE_FILE"

    # Rename in niri
    niri msg action set-workspace-name "$new_name"
    notify-send "Workspace" "Renamed to: $new_name"
    ;;

  delete)
    choice=$(cat "$WORKSPACE_FILE" | fuzzel --dmenu --prompt=" remove >> " --width=40)
    [ -z "$choice" ] && exit 0

    sed -i "/^${choice}$/d" "$WORKSPACE_FILE"
    notify-send "Workspace" "Removed: $choice"
    ;;

  *)
    echo "Usage: niri-workspace [switch|move|rename|delete]"
    exit 1
    ;;
esac
