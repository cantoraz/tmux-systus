#!/usr/bin/env -S bash -e
#
# Author: Cantoraz Chou <cantoraz@gmail.com>
#
# This file is part of tmux-systus.
#
# tmux-systus is free software: you can redistribute it and/or modify it
# under the terms of the GNU General Public License as published by the
# Free Software Foundation, either version 3 of the License, or (at your
# option) any later version.
#
# tmux-systus is distributed in the hope that it will be useful, but
# WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
# General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with tmux-systus. If not, see <https://www.gnu.org/licenses/>.

CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

SYSTUS_PLACEHOLDERS=(
  "entropy"
  "load_average"
  "logo"
  "processes"
  "release"
  "uptime"
  "users"
)

get_tmux_option() {
  local option
  local default_value
  local option_value
  option="$1"
  default_value="$2"
  option_value="$(tmux show-option -qv "$option")"
  if [ -z "$option_value" ]; then
    option_value="$(tmux show-option -gqv "$option")"
  fi

  if [ -z "$option_value" ]; then
    echo "$default_value"
  else
    echo "$option_value"
  fi
}

set_tmux_option() {
  local option=$1
  local value=$2
  tmux set-option -gq "$option" "$value"
}

interpolate() {
  local interpolated="$1"
  for ((i = 0; i < ${#SYSTUS_PLACEHOLDERS[@]}; i++)); do
    # Construct the command to execute the script with the appropriate flags
    local command="#($CURRENT_DIR/scripts/${SYSTUS_PLACEHOLDERS[$i]})"

    # Replace the #{...} placeholder with the actual command in the option value
    interpolated=${interpolated//\#\{${SYSTUS_PLACEHOLDERS[$i]}\}/$command}
  done
  echo "$interpolated"
}

# Update tmux status option with specific script command
update_tmux_option() {
  local option
  local option_value
  local new_option_value
  option=$1
  option_value=$(get_tmux_option "$option")
  new_option_value=$(interpolate "$option_value")

  # Update the tmux option with the new value
  set_tmux_option "$option" "$new_option_value"
}

setup() {
  . "$CURRENT_DIR/scripts/include/util"
  get_distro || true
  tmux set-environment -g TMUX_SYSTUS__DISTRO "$_RET"
}

main() {
  setup
  update_tmux_option 'status-right'
  update_tmux_option 'status-left'
}
main

# Local Variables:
# mode: bash-ts
# sh-basic-offset: 2
# End:
# vim: ft=bash ts=2 sts=2 sw=2 et
