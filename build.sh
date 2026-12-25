
#!/bin/bash
set -e

LLVM_DIR="/usr/local/opt/llvm"
CLANG="$LLVM_DIR/bin/clang++"
ROOT="$(cd "$(dirname "$0")" && pwd)"

SOURCE="${1:?Usage: ./build.sh path/to/main.cpp}"

# Resolve relative source path from project root
if [[ "$SOURCE" != /* ]]; then
    SOURCE="$ROOT/$SOURCE"
fi

CHAPTER="$(cd "$(dirname "$SOURCE")" && pwd)"
BUILD_DIR="$CHAPTER/build"
STD_PCM="/tmp/cpp_modules/std.pcm"

mkdir -p "$BUILD_DIR" /tmp/cpp_modules

# 1. Build standard library module
STD_CPPM="$(find -L "$LLVM_DIR" -name std.cppm -print -quit)"

if [ ! -f "$STD_PCM" ]; then
    echo "Building std module..."

    "$CLANG" -std=c++23 -stdlib=libc++ \
        -Wno-reserved-module-identifier \
        --precompile "$STD_CPPM" \
        -o "$STD_PCM"
fi

# 2. Build chapter modules
MODULE_FLAGS=()
OBJECTS=()

for CPPM in "$CHAPTER"/*.cppm; do
    [ -f "$CPPM" ] || continue

    MODULE_NAME="$(sed -n \
        's/^[[:space:]]*export[[:space:]]*module[[:space:]]*\([A-Za-z0-9_]*\)[[:space:]]*;.*/\1/p' \
        "$CPPM" | head -n 1)"

    if [ -z "$MODULE_NAME" ]; then
        echo "Cannot detect module name: $CPPM"
        exit 1
    fi

    echo "Building module: $MODULE_NAME"

    "$CLANG" -std=c++23 -stdlib=libc++ \
        -fmodule-file=std="$STD_PCM" \
        --precompile "$CPPM" \
        -o "$BUILD_DIR/$MODULE_NAME.pcm"

    "$CLANG" -std=c++23 -stdlib=libc++ \
        -fmodule-file=std="$STD_PCM" \
        -c "$CPPM" \
        -o "$BUILD_DIR/$MODULE_NAME.o"

    MODULE_FLAGS+=(
        "-fmodule-file=$MODULE_NAME=$BUILD_DIR/$MODULE_NAME.pcm"
    )

    OBJECTS+=("$BUILD_DIR/$MODULE_NAME.o")
done

# 3. Build current source
echo "Building $SOURCE..."

"$CLANG" -std=c++23 -stdlib=libc++ \
    -fmodule-file=std="$STD_PCM" \
    "${MODULE_FLAGS[@]}" \
    -g "$SOURCE" \
    "${OBJECTS[@]}" \
    -o "$BUILD_DIR/current_active_app"

echo "Build successful: $BUILD_DIR/current_active_app"

# 4. Generate compile_commands.json for clangd
python3 - "$ROOT" "$CHAPTER" "$SOURCE" "$CLANG" "$STD_PCM" "$BUILD_DIR" <<'PY'
import json
import sys
from pathlib import Path

root, chapter, source, clang, std_pcm, build_dir = sys.argv[1:]

modules = []

for pcm in Path(build_dir).glob("*.pcm"):
    if pcm.name == "std.pcm":
        continue
    modules.append(f"-fmodule-file={pcm.stem}={pcm}")

command = [
    clang,
    "-std=c++23",
    "-stdlib=libc++",
    f"-fmodule-file=std={std_pcm}",
    *modules,
    "-g",
    "-c",
    source,
    "-o",
    str(Path(build_dir) / "current_active_app.o"),
]

database = [{
    "directory": chapter,
    "file": source,
    "arguments": command
}]

with open(Path(root) / "compile_commands.json", "w") as f:
    json.dump(database, f, indent=2)

print("Updated compile_commands.json")
PY
