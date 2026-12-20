#!/usr/bin/env bash
# Checks that dates keep their day, and moments their instant, when a device
# changes time zone (ADR 0032). Dart cannot change zone while it runs, so each
# trip is three test runs under different TZ values sharing a folder.
set -euo pipefail
cd "$(dirname "$0")/.."

trip() {
  local home="$1" away="$2" dir
  dir="$(mktemp -d)"
  echo "== $home -> $away -> $home"
  local phase zone
  for phase in home away back; do
    zone="$home"
    [[ "$phase" == away ]] && zone="$away"
    TZ="$zone" TRAYZERO_TRAVEL_PHASE="$phase" TRAYZERO_TRAVEL_DIR="$dir" \
      TRAYZERO_TRAVEL_HOME="$home" TRAYZERO_TRAVEL_AWAY="$away" \
      flutter test --no-pub test/time_zone/travel_test.dart
  done
  rm -rf "$dir"
}

trip Asia/Singapore Europe/London       # West: home's midnight is the day before.
trip America/Los_Angeles Asia/Tokyo     # East: home's midnight is mid-afternoon.
trip Europe/London America/New_York
