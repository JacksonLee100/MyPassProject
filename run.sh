#!/bin/bash
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

echo "--- Step 1: Compiling test.c ---"
# 使用 -Xclang -disable-O0-optnone 是为了从源头干掉 optnone 属性
/usr/bin/clang-18 -S -emit-llvm -Xclang -disable-O0-optnone "$DIR/test.c" -o "$DIR/build/test.ll"

echo "--- Step 2: Running MyPass ---"
# 运行 opt，显式调用我们的 pass
/usr/bin/opt-18 -load-pass-plugin="$DIR/build/libMyPass.so" \
                -passes="mypass" \
                -S "$DIR/build/test.ll" -o "$DIR/build/output.ll"

echo "--- Step 3: Verifying Results ---"
if grep -q "wibu_protected" "$DIR/build/output.ll"; then
    echo "SUCCESS: Symbols have been obfuscated!"
    grep "define" "$DIR/build/output.ll"
else
    echo "FAILED: Symbols not changed. Dumping current define lines:"
    grep "define" "$DIR/build/output.ll"
fi
