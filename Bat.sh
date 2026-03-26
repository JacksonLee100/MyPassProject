# 1. 进入你的项目文件夹 (确保 CMakeLists.txt 在这里面)
cd /home/lz56786/Documents/MyProject/

# 2. 如果 build 文件夹已经存在且报错，先把它删了清空状态
rm -rf build

# 3. 创建并进入 build 文件夹
mkdir build && cd build

# 4. 运行 CMake (注意那两个点 ".." 代表 CMakeLists.txt 在上一级目录)
cmake ..

# 5. 编译
make

# 6. back to root
cd ..

# 7. run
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
