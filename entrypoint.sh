#!/usr/bin/env bash
set -euo pipefail

BASE=/data/Terraria/tModLoader
CFG=/data/serverconfig.txt
mkdir -p "$BASE/Worlds" "$BASE/Mods"

if [ ! -f "$CFG" ]; then
  cat > "$CFG" <<CONF
world=$BASE/Worlds/${WORLDNAME:-ray}.wld
autocreate=${AUTOCREATE:-2}
worldname=${WORLDNAME:-ray}
difficulty=${DIFFICULTY:-3}
maxplayers=${MAXPLAYERS:-4}
port=${PORT:-27777}
password=${PASSWORD:-}
language=${LANGUAGE:-zh-Hans}
secure=1
CONF
fi

# 控制台输入走 FIFO，便于 docker exec 发命令、停服时先保存
rm -f /tmp/in && mkfifo /tmp/in
exec 3<>/tmp/in

./start-tModLoaderServer.sh -nosteam -config "$CFG" <&3 &
SRV=$!

term() { echo "exit" > /tmp/in; wait "$SRV" || true; }
trap term TERM INT

wait "$SRV"
