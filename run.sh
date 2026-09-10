#!/bin/bash
# Launch Dachsy immediately or build & launch if not yet packaged
cd "$(dirname "$0")"

if [ -d "Dachsy.app" ]; then
    open Dachsy.app
else
    ./build_app.sh --run
fi
