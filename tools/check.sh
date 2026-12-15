#!/bin/sh
set -eu
for f in FarmSession/*.lua; do luajit -bl "$f" /dev/null; done
luajit tests/field.lua
luajit tests/hud.lua
for lang in ruRU enUS deDE; do luajit tests/board.lua /dev/null "$lang"; done
