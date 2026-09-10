#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if [[ -d Dachsy.app ]]; then
    open Dachsy.app
else
    exec ./build_app.sh --run
fi
