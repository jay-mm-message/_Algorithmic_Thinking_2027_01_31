
#!/bin/bash
set -e

LLVM_DIR="/usr/local/opt/llvm"
CLANG="$LLVM_DIR/bin/clang++"
ROOT="$(cd "$(dirname "$0")" && pwd)"

SOURCE="${1:-$PWD/main.cpp}"

if [[ "$SOURCE" != /* ]]; then
    SOURCE="$PWD/$SOURCE"
fi

CHAPTER="$(cd "$(dirname "$SOURCE")" && pwd)"

BUILD_DIR="$CHAPTER/build"
STD_PCM="/tmp/cpp_modules/std.pcm"

mkdir -p "$BUILD_DIR" /tmp/cpp_modules

# 1. Find standard library module
STD_CPPM="$(find -L "$LLVM_DIR" -name std.cppm -print -quit)"

if [ ! -f "$STD_PCM" ]; then
    echo "Building std module..."
    "$CLANG" -std=c++23 -stdlib=libc++ \
        -Wno-reserved-module-identifier \
        --precompile "$STD_CPPM" -o "$STD_PCM"
fi

# 2. Compile chapter modules
MODULE_FLAGS=()
OBJECTS=()

for CPPM in "$CHAPTER"/*.cppm; do
    [ -f "$CPPM" ] || continue

    MODULE_NAME="$(sed -n 's/^[[:space:]]*export[[:space:]]module[[:space:]]\([A-Za-z0-9_]*\)[[:space:]]*;.*/\1/p' "$CPPM" | head -n 1)"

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

    MODULE_FLAGS+=("-fmodule-file=$MODULE_NAME=$BUILD_DIR/$MODULE_NAME.pcm")
    OBJECTS+=("$BUILD_DIR/$MODULE_NAME.o")
done

# 3. Compile main.cpp and link
echo "Building main.cpp..."

"$CLANG" -std=c++23 -stdlib=libc++ \
    -fmodule-file=std="$STD_PCM" \
    "${MODULE_FLAGS[@]}" \
    -g "$CHAPTER/main.cpp" \
    "${OBJECTS[@]}" \
    -o "$BUILD_DIR/current_active_app"

echo "Build successful: $BUILD_DIR/current_active_app"
