#!/usr/bin/env bash
# La batería vive en tools/tests.py; este .sh es la entrada de siempre (`npm run test:godot`, CLAUDE.md).
exec python3 -I "$(dirname "$0")/tests.py" "$@"
