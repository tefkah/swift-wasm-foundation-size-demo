#!/bin/bash
set -e

TARGETS=("hello-essentials" "hello-foundation" "usage-essentials" "usage-foundation")
SDK="swift-6.3.3-RELEASE_wasm"
export TOOLCHAINS=org.swift.633202606251a

echo "Building all targets with SDK: $SDK (release)"
echo ""

swift package clean 2>/dev/null || true

for target in "${TARGETS[@]}"; do
    echo "Building $target..."
    swift build --swift-sdk "$SDK" -c release --product "$target" 2>&1 | grep -v "^warning:"
done

echo ""
echo "=== WASM Binary Sizes (release) ==="
echo ""
printf "%-25s %12s %8s\n" "Target" "Bytes" "MB"
printf "%-25s %12s %8s\n" "------" "-----" "--"

for target in "${TARGETS[@]}"; do
    binary=".build/wasm32-unknown-wasip1/release/$target.wasm"
    if [ -f "$binary" ]; then
        size=$(stat -f%z "$binary" 2>/dev/null || stat --format=%s "$binary" 2>/dev/null)
        mb=$(echo "scale=2; $size / 1048576" | bc)
        printf "%-25s %12s %8s\n" "$target" "$size" "${mb} MB"
    else
        printf "%-25s %12s\n" "$target" "FAILED"
    fi
done

if command -v wasm-opt &>/dev/null; then
    echo ""
    echo "=== After wasm-opt -Oz + strip (deployment size) ==="
    echo ""
    printf "%-25s %12s %8s\n" "Target" "Bytes" "MB"
    printf "%-25s %12s %8s\n" "------" "-----" "--"

    for target in "${TARGETS[@]}"; do
        binary=".build/wasm32-unknown-wasip1/release/$target.wasm"
        optimized="/tmp/$target-opt.wasm"
        if [ -f "$binary" ]; then
            wasm-opt -Oz --strip-debug --strip-producers "$binary" -o "$optimized" 2>/dev/null
            size=$(stat -f%z "$optimized" 2>/dev/null || stat --format=%s "$optimized" 2>/dev/null)
            mb=$(echo "scale=2; $size / 1048576" | bc)
            printf "%-25s %12s %8s\n" "$target" "$size" "${mb} MB"
        fi
    done
fi
