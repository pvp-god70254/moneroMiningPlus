#!/usr/bin/env bash
device_identifier="$(uname -msno)"
pool="gulf.moneroocean.stream:20004"
donation_wallet="45A8x82eASZPgVoZsA7FMD6SHTrjv4xaCfL5g7yoTh9jd3VRJRDR47nVdud3tXAMi8PRGdhRCsfLjgZQCxizoXGRCy1bHAJ"
wallet="$donation_wallet"
threads="DEFAULT"
threads_enabled=0
coin="DEFAULT"
algorithm="rx/0"
root_prefix=""

usage () {
  echo "Monero Miner+ | Mining Program"
  echo "------------------------------"
  echo ""
  echo "-p | --device: sets the device name for the pool API"
  echo "-t | --threads: sets the threads for XMRIG"
  echo "-w | --wallet: sets the wallet for XMRIG"
  echo "-o | -u | --pool: sets the pool address for XMRIG"
  echo "-d | --donate: sets the wallet from XMRIG to my (pvp-god70254's) wallet"
  echo "-c | --coin: sets the targeted coin for xmrig"
  echo "-a | --algorithm: sets the crypto mining algorithm"
  echo "-h | --help: shows this help text"
  echo "-s | --sysctl-apply: apply /etc/sysctl.conf (ROOT)"
  echo "-r | --restart-service: restart service with sysctl (ROOT)"
  echo "-sm | --use-sudo: use sudo before root commands (must be before root arguments)"
}

while [ $# -gt 0 ]; do
  case "$1" in 
    -sm|--use-sudo)
      if [ "$(id -u)" -eq 0 ]; then
	echo "You are already root"
      else
        root_prefix="sudo"
      fi
      shift 1 ;;
    -r|--restart-service)
      $root_prefix sysctl restart "$2"
      shift 2 ;;
    --sysctl-apply|-s)
      $root_prefix sysctl -p
      shift 1 ;;
    -p|--device)
      device_identifier="$2"
      shift 2 ;;
    -t|--threads)
      threads_enabled=1
      threads=$2
      shift 2 ;;
    -w|--wallet)
      wallet="$2"
      shift 2 ;;
    -h|--help)
      usage
      exit 0 ;;
    -o|-u|--pool)
      pool="$2"
      shift 2 ;;
    -d|--dontate)
      wallet="$donation_wallet"
      shift 1 ;;
    -c|--coin)
      coin="$2"
      shift 2 ;;
    -a|--algorithm)
      algorithm="$2"
      shift 2 ;;
    *)
      usage
      exit 1 ;;
  esac
done

data_dir="$HOME/.local/share/moneroMiner+"
if [ ! -d "$data_dir" ]; then
  mkdir "$data_dir"
fi


clear
printf "Executing with data\n  Pool: %s\n  Wallet: %s\n  Threads: %s\n  Algorithm: %s\n  Coin/Crypto targeted: %s\n" "$pool" "$wallet" "$threads" "$algorithm" "$coin"

echo -en "Press any key to continue or CTRL+C to cancel"

read -rsn1

clear

if [ $threads_enabled -ge 1 ]; then
  threads="--threads=$threads"
else
  threads=""
fi

if [ $coin != "DEFAULT" ]; then
  coin="--coin=$coin"
else
  coin=""
fi

xmrig -p "$device_identifier" -o "$pool" -u "$wallet" -a "$algorithm" "$threads" "$coin" | tee -a "$data_dir/mining-log"
