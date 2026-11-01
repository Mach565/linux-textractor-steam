#!/usr/bin/bash
# TODO:
# Add completions

version="2.0"

# Unfortunately cannot have both set -u and proton/textractor overrides via
# path, or using an game's id directly, due to it causing the script to fail
# when failing to find a match in the relevant associative arrays
set -eo pipefail

# Adapted from https://xdgbasedirectoryspecification.com/
function get_config_dir {
  unset CFG_FILE; CFG_FILE=

  local config_dir="${XDG_CONFIG_HOME-}"

  # If the value of the environment variable is unset, empty or not an absolute path, use the default
  if [ -z "$config_dir" ] || [ "${config_dir::1}" != '/' ]; then
    CFG_FILE="$HOME/.config/textractor_steam/config"
    return
  fi

  # The value of the environment variable is valid; use it
  CFG_FILE="$config_dir/textractor_steam/config"
}

usage="Launch Textractor inside of a Steam game's Proton prefix
Usage:
    $(basename $0) [options] [--] <appid|name>
    $(basename $0) -h | --help
    $(basename $0) --list <option>
    $(basename $0) -V | --version
Options:
    -h, --help                              Display this help text and exit
    -V, --version                           Display version and exit
    -l, --launch                            Attempt to launch the game before launching Textractor
    -s, --skip-launch                       Launch Textractor without attempting to launch the game (default)
    -d, --delay <sec>                       Delay Textractor by that number of seconds after launching the game
    -p, --proton <name|path>                Override  version with either the path or a predefined name
    -t, --textractor <name|path>            Override Textractor with either the path or a predefined name
    --list <games|protons|textractors>      List all defined games, Textractor versions, or Proton versions"

function print_help {
    echo "$usage"
    exit 1
}

function print_version {
    echo "$version"
    exit 1
}

function list {
    if [ "$1" = "protons" ]; then
        for i in "${!proton_paths[@]}"
        do
            echo "$i"
        done
    elif [ "$1" = "textractors" ]; then
        for i in "${!textractor_paths[@]}"
        do
            echo "$i"
        done
    elif [ "$1" = "games" ]; then
        for i in "${!game_list[@]}"
        do
            echo "$i"
        done
    fi
    exit
}

function name_to_ID {
    if [[ -z "${game_list[$1]}" ]]; then
        appid=$1
    else
        appid="${game_list[$1]}"
    fi
}

get_config_dir

source "$CFG_FILE"

OPTS=`getopt -o hVlsd:p:t: --long help,version,launch,skip-launch,delay:,proton:,textractor:,list: -n 'textractor_steam' -- "$@"`

if [ $? -ne 0 ]; then
    echo "Failed parsing options." >&2
    exit 1
fi

eval set -- "$OPTS"
unset OPTS

while true; do
    case "$1" in
        -h | --help)
            print_help
            ;;
        -V | --version)
            print_version
            ;;
        -l | --launch)
            launch=true
            shift
            continue
            ;;
        -s | --skip-launch)
            launch=false
            shift
            continue
            ;;
        -d | --delay)
            delay=$2
            shift 2
            continue
            ;;
        -p | --proton)
            if [[ -z "${proton_paths[$2]}" ]]; then
                proton=$2
            else
                proton="${proton_paths[$2]}"
            fi
            shift 2
            continue
            ;;
        -t | --textractor)
            if [[ -z "${textractor_paths[$2]}" ]]; then
                textractor=$2
            else
                textractor="${textractor_paths[$2]}"
            fi
            shift 2
            continue
            ;;
        --list)
            if [ "$2" = "protons" -o "$2" = "textractors" -o "$2" = "games" ]; then
                list $2
            else
                echo "Invalid argument for list: $2"
                print_help
            fi
            ;;
        --)
            shift
            break
            ;;
        *)
            echo "Error parsing options. Expected option, got $1"
            print_help
            ;;
    esac
done

if [[ -z "$1" ]]; then
    print_help
fi

name=$1
name_to_ID $name
# See config file for the definition of this function
id_overrides $appid

if [ "$launch" = true ]; then
    echo "Launching game"
    steam -applaunch $appid
    echo "Waiting $delay seconds before launching Textractor"
    sleep $delay
fi

export STEAM_COMPAT_DATA_PATH="$compat_data_path/$appid"
export WINEPREFIX="$STEAM_COMPAT_DATA_PATH/pfx"
cmd=("$proton" runinprefix "$textractor")
"${cmd[@]}"
