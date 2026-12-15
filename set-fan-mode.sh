#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if command -v p37ec-aorus15g &>/dev/null; then
    EC_BIN="p37ec-aorus15g"
elif [[ -x "$SCRIPT_DIR/p37ec-aorus15g" ]]; then
    EC_BIN="$SCRIPT_DIR/p37ec-aorus15g"
elif [[ -x "/usr/bin/p37ec-aorus15g" ]]; then
    EC_BIN="/usr/bin/p37ec-aorus15g"
elif [[ -x "/usr/local/bin/p37ec-aorus15g" ]]; then
    EC_BIN="/usr/local/bin/p37ec-aorus15g"
else
    EC_BIN=""
fi

display_usage() {
  echo "Usage: $(basename "$0") [fan-mode] [fan-speed]"
  echo ""
  echo "Without arguments: display current fan mode"
  echo ""
  echo "Arguments:"
  echo "  fan-mode  : <Fan mode to set>"
  echo "  fan-speed : <Fan speed in % for \"fix\" and \"automax\" modes>"
  echo ""
  echo "Fan modes: normal | quiet | gaming | deepcontrol | fix | automax"
  echo ""
  echo "Examples:"
  echo "  $(basename "$0")            # display current fan mode"
  echo "  $(basename "$0") normal     # set fan mode to \"normal\""
  echo "  $(basename "$0") fix 50     # set fan mode to \"fix\" with fan speed 50%"
  echo ""
  echo "See: https://github.com/rcassani/p37-ec-aorus15g"
}

exists_in_list() {
  local list="$1"
  local word="$2"
  if [[ "$list" =~ (" "|^)$word(" "|$) ]]; then
    echo 1
  else
    echo 0
  fi
}

validate_fan_speed() {
  local speed="$1"
  if ! [[ "$speed" =~ ^[0-9]+$ ]] || [[ "$speed" -lt 30 || "$speed" -gt 100 ]]; then
    echo "0x00"
  else
    local speed_dec=$((speed * 229 / 100))
    printf '0x%X\n' "$speed_dec"
  fi
}

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  display_usage
  exit 0
fi

listModes="normal quiet gaming deepcontrol fix automax"
isValidMode="$(exists_in_list "$listModes" "${1:-}")"
if [[ -n "${1:-}" && "$isValidMode" -eq 0 ]]; then
  echo "Fan mode \"$1\" is not supported"
  exit 1
fi

extra=""
if [[ "${1:-}" == "fix" || "${1:-}" == "automax" ]]; then
  if [[ "$#" -ne 2 ]]; then
    echo "Fan speed % is needed for \"$1\" mode"
    exit 1
  fi
  fan_speed_hex="$(validate_fan_speed "$2")"
  if [[ "$fan_speed_hex" == "0x00" ]]; then
    echo "Fan speed needs to be >= 30% and <= 100%"
    exit 1
  fi
  extra=", fan speed: $2%"
fi

# Delegate writes to aorus-fan if EC binary isn't usable directly
if [[ -z "$EC_BIN" ]] || ! modprobe ec_sys write_support=1 >/dev/null 2>&1 || [[ ! -w /sys/kernel/debug/ec/ec0/io ]]; then
  if command -v aorus-fan &>/dev/null; then
    if [[ -n "${1:-}" ]]; then
      exec aorus-fan "$@"
    else
      exec aorus-fan status
    fi
  fi
  echo "ERROR: p37ec-aorus15g / ec_sys unavailable." >&2
  exit 1
fi

if [[ -n "${1:-}" ]]; then
  fan_mode="$1"
  "$EC_BIN" 0x08.6 0
  "$EC_BIN" 0x06.4 0
  "$EC_BIN" 0x0D.0 0
  "$EC_BIN" 0x0D.7 0
  "$EC_BIN" 0x0C.4 0
  case "$1" in
    normal)      ;;
    quiet)       "$EC_BIN" 0x08.6 1 ;;
    gaming)      "$EC_BIN" 0x0C.4 1 ;;
    deepcontrol) "$EC_BIN" 0x0D.7 1 ;;
    fix)
      "$EC_BIN" 0xB0 "$fan_speed_hex"
      "$EC_BIN" 0xB1 "$fan_speed_hex"
      "$EC_BIN" 0x06.4 1
      ;;
    automax)
      "$EC_BIN" 0xB0 "$fan_speed_hex"
      "$EC_BIN" 0xB1 "$fan_speed_hex"
      "$EC_BIN" 0x0D.0 1
      ;;
  esac
  echo "Fan mode set to: \"$fan_mode\"$extra"
else
  fan_mode="normal"
  [[ $("$EC_BIN" "0x08.6") -eq 1 ]] && fan_mode="quiet"
  [[ $("$EC_BIN" "0x0C.4") -eq 1 ]] && fan_mode="gaming"
  [[ $("$EC_BIN" "0x0D.7") -eq 1 ]] && fan_mode="deepcontrol"
  [[ $("$EC_BIN" "0x06.4") -eq 1 ]] && fan_mode="fix"
  [[ $("$EC_BIN" "0x0D.0") -eq 1 ]] && fan_mode="automax"

  if [[ "$fan_mode" == "fix" || "$fan_mode" == "automax" ]]; then
    fan_speed_hex=$("$EC_BIN" "0xB0")
    fan_speed=$(( (fan_speed_hex * 100 + 114) / 229 ))
    extra=", fan speed: $fan_speed%"
  fi
  echo "Fan current mode: \"$fan_mode\"$extra"
fi
