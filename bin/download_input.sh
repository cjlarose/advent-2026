#!/usr/bin/env bash

inputs_dir=./inputs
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
  url='https://adventofcode.com/2026/day/'$problem_number'/input'
  output_filename="$inputs_dir/$problem_number".txt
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
