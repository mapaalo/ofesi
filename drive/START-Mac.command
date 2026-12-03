#!/bin/bash
# Ofesi for Mac and Linux. Mac: double-click to start. Linux: START-Linux.sh runs this file.
# Close this window to stop Ofesi.
cd "$(dirname "$0")" || exit 1
PORT=8765
# shortcut: Linux needs curl, which a fresh Ubuntu lacks; fall back to wget if that turns people away.
command -v curl >/dev/null || { echo "Ofesi needs curl. Install it with:  sudo apt install curl"; exit 1; }
if [ "$(uname -s)" = Darwin ]; then
  OS=mac; if [ "$(uname -m)" = arm64 ]; then PKG=macos-arm64; else PKG=macos-x64; fi
  CACHE="$HOME/Library/Caches/Ofesi"
  show() { open "$1"; }
  sha() { shasum -a 256 "$1" | cut -d' ' -f1; }
else
  OS=linux; if [ "$(uname -m)" = aarch64 ]; then PKG=ubuntu-arm64; else PKG=ubuntu-x64; fi
  CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/Ofesi"
  show() { xdg-open "$1" >/dev/null 2>&1 || echo "Open $1 in your web browser."; }
  sha() { sha256sum "$1" | cut -d' ' -f1; }
fi
# Already running (or still loading)? Open that one instead of starting a second copy.
curl -s -m 2 "http://127.0.0.1:$PORT/health" >/dev/null && { show "http://127.0.0.1:$PORT/"; exit 0; }

# Updates: with internet on and a newer release out, fetch it (under 1 MB) and start again. A developer's git checkout is left alone.
# shortcut: replaces the app and launchers only; a new engine or model version needs its own step here.
REPO=${OFESI_REPO:-https://github.com/mapaalo/ofesi}
HAVE=$(tr -d '\r\n' < app/version.txt 2>/dev/null)
if [ "$1" != updated ] && [ ! -e ../.git ]; then
  TAG=$(curl -s -m 4 -o /dev/null -w '%{redirect_url}' "$REPO/releases/latest")
  case $TAG in */tag/*) TAG=${TAG##*/} ;; *) TAG= ;; esac
  if [ -n "$TAG" ] && [ "$TAG" != "$HAVE" ]; then
    echo "A newer Ofesi is out: $TAG. Updating, this takes a moment..."
    # A fresh shell does the copy and the restart, because bash is still reading this file.
    UP=$(mktemp -d) && curl -sL -m 60 --fail "$REPO/archive/refs/tags/$TAG.tar.gz" | tar -xz -C "$UP" --strip-components 1 &&
      [ -f "$UP/drive/app/version.txt" ] &&
      exec bash -c 'cp -R "$1/drive/." . ; rm -rf "$1"; exec bash ./START-Mac.command updated' _ "$UP"
    echo "Could not update just now. Carrying on with $HAVE."; echo
  fi
fi
VER=$(cat bin/VERSION.txt)
ENGINE="$CACHE/engine-$VER-${PKG#macos-}"

TGZ="bin/$OS/llama-$PKG.tar.gz"
# The engine is not in git: a copy downloaded from GitHub fetches the official build once.
if [ ! -x "$ENGINE/llama-server" ] && [ ! -f "$TGZ" ]; then
  case $PKG in
    macos-arm64) SHA=c52efb2ff664010329d00a6b88aa253ecb50096999201a69838ae28211161f0a ;;
    macos-x64) SHA=9e9caf083b2fb520ad96631e5f786fce2a344c07d5b81d20fe034aeccf782528 ;;
    ubuntu-arm64) SHA=57f51749ffe9e39291f934a11c10a46aa206d408b835ee9184d0d5298ec23b3c ;;
    *) SHA=5085f946e912b1e6362c0092e348ad6e2d0b3b85306a798212ecfccc3800c62b ;;
  esac
  echo "Welcome to Ofesi. Getting your office ready. This happens only once."
  echo "Downloading the Ofesi engine, about 20 MB."
  mkdir -p "bin/$OS"
  curl -L -# -C - --fail -o "$TGZ.part" "https://github.com/ggml-org/llama.cpp/releases/download/$VER/llama-$VER-bin-$PKG.tar.gz" &&
    [ "$(sha "$TGZ.part")" = "$SHA" ] && mv "$TGZ.part" "$TGZ" || {
    rm -f "$TGZ.part"; echo "The download stopped. Connect to Wi-Fi, then start Ofesi again."
    read -r -p "Press Enter to close."; exit 1; }
fi

# exFAT drives cannot hold the engine's symlinks, so it is unpacked once into this computer's cache.
if [ ! -x "$ENGINE/llama-server" ]; then
  echo "Preparing Ofesi for this computer (first time only)..."
  mkdir -p "$ENGINE" && tar -xzf "$TGZ" -C "$ENGINE" --strip-components 1 || {
    rm -rf "$ENGINE"; echo "Could not prepare Ofesi on this computer."; read -r -p "Press Enter to close."; exit 1; }
fi
if [ $OS = mac ]; then
  # A downloaded copy carries Apple's quarantine flag, and macOS offers to bin unsigned files that have it.
  # shortcut: ad-hoc signing only; a Developer ID signature plus notarisation removes the warnings for good.
  xattr -dr com.apple.quarantine . "$ENGINE" 2>/dev/null
  codesign --force -s - "$ENGINE"/llama-server "$ENGINE"/*.dylib >/dev/null 2>&1
  RAM=$(( $(sysctl -n hw.memsize) / 1073741824 ))
else
  # A bare Linux can lack the engine's OpenMP library; say so in words instead of a loader error.
  MISSING=$(ldd "$ENGINE/llama-server" | awk '/not found/{print $1}')
  [ -z "$MISSING" ] || { echo "This computer is missing:" $MISSING; echo "On Ubuntu or Debian, install it with:  sudo apt install libgomp1"; exit 1; }
  # Linux reports a little less than what is fitted, so round to the nearest GB.
  RAM=$(( ($(awk '/MemTotal/{print $2}' /proc/meminfo) + 524288) / 1048576 ))
fi
# Low-memory computers get the small model. A copy sent without models downloads the right one once.
MODEL=models/model.gguf
[ "$RAM" -lt 12 ] && MODEL=models/small.gguf
[ -f "$MODEL" ] || { [ -f models/model.gguf ] && MODEL=models/model.gguf; }
# Advanced: any other .gguf in the models folder makes the engine serve the whole folder, and the app's Advanced page picks one.
SERVE=(-m "$MODEL")
ls models/*.gguf 2>/dev/null | grep -qEv '/(model|small)\.gguf$' && SERVE=(--models-dir models --models-max 1)

# Someone who brought their own model is not made to download ours.
if [ ! -f "$MODEL" ] && [ "${SERVE[0]}" = -m ]; then
  # Official model files, pinned to one version; the checksum decides whether the download is whole.
  URL=https://huggingface.co/unsloth/Qwen3.5-9B-GGUF/resolve/3885219b6810b007914f3a7950a8d1b469d598a5/Qwen3.5-9B-Q4_K_M.gguf
  SHA=03b74727a860a56338e042c4420bb3f04b2fec5734175f4cb9fa853daf52b7e8
  SIZE=5.7
  if [ "$MODEL" = models/small.gguf ]; then
    URL=https://huggingface.co/unsloth/Qwen3.5-4B-GGUF/resolve/e87f176479d0855a907a41277aca2f8ee7a09523/Qwen3.5-4B-Q4_K_M.gguf
    SHA=00fe7986ff5f6b463e62455821146049db6f9313603938a70800d1fb69ef11a4
    SIZE=2.7
  fi
  echo "First start: downloading the AI model, $SIZE GB. This happens once and needs internet."
  echo "If it stops, start Ofesi again and it carries on from where it stopped."
  echo
  curl -L -# -C - --fail -o "$MODEL.part" "$URL"
  echo; echo "Checking the download..."
  if [ "$(sha "$MODEL.part" 2>/dev/null)" = "$SHA" ]; then
    mv "$MODEL.part" "$MODEL"
  else
    echo "The download is not complete yet. Check the internet, then start Ofesi again to continue."
    read -r -p "Press Enter to close."; exit 1
  fi
fi

if [ "$RAM" -lt 16 ] && [ "$MODEL" = models/model.gguf ]; then
  echo "WARNING: this computer has $RAM GB of memory. Ofesi works best with 16 GB."
  echo "It may be slow. Close other apps first."
  echo
fi

echo "Starting Ofesi. Your browser will open by itself."
echo "Keep this window open while you work. Close it to stop Ofesi."
echo

# Opens the browser once the engine answers; the engine itself runs in this window.
( for _ in $(seq 600); do
    curl -s "http://127.0.0.1:$PORT/health" | grep -q '"ok"' && { show "http://127.0.0.1:$PORT/?own=$(basename "$MODEL" .gguf)"; break; }
    sleep 1
  done ) &

# --ui-mcp-proxy lets the app fetch internet search results; --cors-origins stops other websites reading Ofesi.
"$ENGINE/llama-server" "${SERVE[@]}" --path app --host 127.0.0.1 --port $PORT -c 8192 --jinja --ui-mcp-proxy --cors-origins "http://127.0.0.1:$PORT" || {
  echo; echo "Ofesi could not start. If it is already open in another window, use that one."
  read -r -p "Press Enter to close."; }
