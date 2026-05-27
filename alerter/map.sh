#!/usr/bin/env bash
shares=0
sox_sound_effect=0
show_in_terminal=1
truncate_log=1

usage () {
 echo "Monero Alerter+ | Mining Program"
 echo "-s | --enable-sox: upon an accepted share play a sound effect (REQUIRES SOX)"
 echo "-t | --disable-terminal: upon an accepted share don't print to the terminal"
 echo "-n | --no-truncate: don't truncate log before starting alerter"
 echo "-h | --help: print this help text"
 echo "-o | --offset: set accepted shares from 0 -> X"
}

while [ $# -gt 0 ]; do
  case "$1" in 
    -s|--enable-sox)
      sox_sound_effect=1
      shift 1 ;;
    -o|--offset)
      shares="$2"
      shift 2 ;;
    -t|--disable-terminal)
      show_in_terminal=0
      shift 1 ;;
    -n|--no-truncate)
      truncate_log=0
      shift 1 ;;
    -h|--help)
      usage
      exit 0 ;;
    *)
      usage
      exit 1 ;;
  esac
done

data_dir="$HOME/.local/share/moneroMiner+"
if [ ! -d "$data_dir" ]; then
  mkdir "$data_dir"
fi

if [ $truncate_log -ge 1 ]; then
  echo "" > "$data_dir/mining-log"
fi

clear

tail -f "$data_dir/mining-log"  | while read -r line; do
  if [[ $line = *"cpu"*"accepted"* ]]; then
    ((shares++))
    if [ $show_in_terminal -ge 1 ]; then
      printf "+1 Share\n  Shares: %i\n" $shares
    fi

    if [ $sox_sound_effect -ge 1 ]; then
      play -nq synth .25 sine 6000 pluck F#7 sine 190 pluck F5 sine 750 pluck C#3  &>/dev/null
    fi
  fi
done
  
