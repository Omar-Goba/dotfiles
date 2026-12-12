#!/bin/sh

# Print the unit with the value so machines without a battery show nothing.
if command -v pmset >/dev/null 2>&1; then
  pmset -g ps | grep -Eo '[0-9]+%' | head -n 1
elif command -v upower >/dev/null 2>&1; then
  battery=$(upower -e | grep -m1 battery)
  if [ -n "$battery" ]; then
    upower -i "$battery" | awk '/percentage:/ {print $2; exit}'
  fi
fi
