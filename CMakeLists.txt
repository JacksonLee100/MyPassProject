cmake_minimum_required(VERSION 3.10)
project(MyPassProject)

# 修改前: find_package(LLVM 18 REQUIRED CONFIG)
# 修改后:
find_package(LLVM REQUIRED CONFIG)

# 打印一下找到的版本，面试时可以吹牛说你处理过版本兼容
message(STATUS "Found LLVM ${LLVM_PACKAGE_VERSION}")

add_definitions(${LLVM_DEFINITIONS})
include_directories(${LLVM_INCLUDE_DIRS})
link_directories(${LLVM_LIBRARY_DIRS})

add_library(MyPass MODULE MyPass.cpp)

# LLVM 18 必须开启 C++17 或更高
set_target_properties(MyPass PROPERTIES 
    COMPILE_FLAGS "-fno-rtti"
    CXX_STANDARD 17
    CXX_STANDARD_REQUIRED ON
)
