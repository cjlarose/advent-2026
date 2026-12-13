#!/usr/bin/env bash

# Inputs are shared by every checkout of the repo. Keep in sync with
# inputsDirectory in src/Advent/Input.hs.
inputs_dir="${ADVENT_INPUTS_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/advent-of-code/2026}"
session_cookie_file="${XDG_CONFIG_HOME:-$HOME/.config}/advent-of-code/session-cookie"

if [[ $# -lt 1 ]]
then
  echo 'Usage : download_input.sh problem_number [problem_number]...' >&2
  exit 1
fi

if [[ -n $ADVENT_SESSION_COOKIE ]]
then
  session_cookie=$ADVENT_SESSION_COOKIE
elif [[ -r $session_cookie_file ]]
then
  session_cookie=$(tr -d '[:space:]' < "$session_cookie_file")
else
  echo "Set ADVENT_SESSION_COOKIE or put your session cookie in $session_cookie_file" >&2
  exit 1
fi

mkdir -p "$inputs_dir"

for problem_number in "$@"; do
  output_filename="$inputs_dir/$problem_number".txt
  if [[ -s $output_filename ]]
  then
    echo "Input for day $problem_number already downloaded: $output_filename" >&2
    continue
  fi
  url='https://adventofcode.com/2026/day/'$problem_number'/input'
  if ! curl --silent --show-error --fail "$url" \
    -H "Cookie: session=$session_cookie" \
    -A 'github.com/cjlarose/advent-2026/blob/main/bin/download_input.sh by cjlarose@gmail.com' \
    -o "$output_filename"
  then
    echo "Failed to download input for day $problem_number" >&2
    rm -f "$output_filename"
    exit 1
  fi
done
