#!/usr/bin/env sh
set -eu
violations=$(grep -rl 'package:http' lib/ | grep -v '^lib/core/api/' | grep -v '_repository.dart$' || true)
[ -z "$violations" ] || { echo "$violations"; exit 1; }
