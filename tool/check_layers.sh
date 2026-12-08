#!/usr/bin/env bash

cd "$(dirname "$0")/.." || exit 2
status=0
report() { [ -n "$1" ] && { echo "$1"; status=1; }; }

report "$(grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart)"

report "$(grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api)"

report "$(grep -rl "fromEnvironment" lib/ | grep -v core/env.dart)"

report "$(grep -rln "Http[A-Za-z]*Repository(" lib/ | grep -v -e main.dart -e 'http_[a-z_]*_repository.dart')"

report "$(grep -rn "catch (e) {}" lib/)"

report "$(grep -rn "print(" lib/ | grep -v "debugPrint")"

[ $status -eq 0 ] && echo "OK: all 6 layer rules hold."
exit $status
