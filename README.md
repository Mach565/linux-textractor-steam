# Texthookers for Steam on Linux

Easily launch a Windows texthooker (such as [Textractor](https://github.com/Artikash/Textractor) or [LunaTL](https://github.com/HIllya51/LunaTranslator)) for Windows games on Steam on GNU/Linux.

## Requirements

* Steam
* A Bash interpreter
* A texthooker of your choice
* util-linux (For getopt)

## Installation

### Manual
At this time only manual installation is supported
1. Download the [textractor_steam.sh](./textractor_steam.sh) script somewhere safe.
2. Mark the script as executable, either through your DE of choice or running `chmod +x textractor_steam.sh` on the command line
3. Download the [configuration file](./config/config) to ~/.config/textractor_steam/config (or wherever you have XDG_CONFIG_HOME set to)
4. Adjust the configuration file to suit your needs (adding additional Proton versions, textractor paths, more predefined games etc.). While I've tried to make most of the file usable straight out of the box, you will likely need to make some adjustments.

## How to use
### Examples
1. `./textractor_steam.sh 264380` Launch the script in the prefix of [Narcissu 1st & 2nd](https://store.steampowered.com/app/264380/Narcissu_1st__2nd/)

2. `./textractor_steam.sh Narcissu` Launch the script in the prefix of whatever `Narcissu` is defined as (with the default configuration file, it is the same as 1).

3. `./textractor_steam.sh Narcissu -p proton-exp` Same as the above, but overriding the proton version with a predefined version named "proton-exp".

4. `./textractor_steam.sh Narcissu --texthooker /path/to/other/texthooker` Same as the above, but overriding the texthooker with a file path.

5. `./textractor_steam.sh 310360 -l` Launch [Higurashi When They Cry Hou - Ch.1 Onikakushi](https://store.steampowered.com/app/310360/Higurashi_When_They_Cry_Hou__Ch1_Onikakushi/), then wait some time (default 10 seconds), and launch Textractor in the prefix for the game

6. `./textractor_steam.sh --help` List all options
