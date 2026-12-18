#!/bin/sh
# Link the retail assets*.pk3 and the OpenJK server binaries into a base path, keep configs in /ja, run openjkded.
set -eu
BASE=/tmp/ja-base
mkdir -p "$BASE/base" /ja/base
for f in /gamedata/base/* /gamedata/Base/*; do
  [ -f "$f" ] || continue
  n=$(basename "$f")
  case "$(echo "$n" | tr 'A-Z' 'a-z')" in *.pk3) ln -sf "$f" "$BASE/base/$n" ;; esac
done
ls "$BASE"/base/*.pk3 >/dev/null 2>&1 || { echo "No .pk3 files under /gamedata/base (mount your Jedi Academy GameData/base folder there)." >&2; exit 1; }
BIN=$(find /opt/openjk -name 'openjkded*' -type f | head -1)
cp -f "$BIN" "$BASE/openjkded"
find /opt/openjk -name 'jampgame*.so' -exec cp -f {} "$BASE/base/" \;
[ -e /ja/base/server.cfg ] || cp /opt/server.cfg /ja/base/server.cfg
cd "$BASE"
exec ./openjkded +set fs_basepath "$BASE" +set fs_homepath /ja +set dedicated 2 +set net_port "$PORT" \
  +set sv_hostname "$HOSTNAME" +set sv_maxclients "$MAXCLIENTS" +set g_gametype "$GAMETYPE" \
  +exec server.cfg ${EXTRA_ARGS} +map "$START_MAP"
