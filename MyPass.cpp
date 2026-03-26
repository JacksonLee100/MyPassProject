#include "llvm/Passes/PassBuilder.h"
#include "llvm/Passes/PassPlugin.h"
#include "llvm/IR/Function.h"
#include "llvm/Support/raw_ostream.h"

using namespace llvm;

namespace {
    struct MyPass : public PassInfoMixin<MyPass> {
        PreservedAnalyses run(Function &F, FunctionAnalysisManager &FAM) {
            // 1. 强制移除阻碍混淆的属性
            if (F.isDeclaration()) return PreservedAnalyses::all();
            
            F.removeFnAttr(Attribute::OptimizeNone);
            F.removeFnAttr(Attribute::NoInline);

            // 2. 打印调试信息到终端
            llvm::errs() << ">>> [WIBU-PASS] Processing: " << F.getName() << "\n";

            // 3. 执行重命名（混淆核心）
            if (F.getName() != "main" && !F.getName().starts_with("wibu_")) {
                std::string oldName = F.getName().str();
                F.setName("wibu_protected_" + oldName);
                llvm::errs() << "    [CHANGED] " << oldName << " -> " << F.getName() << "\n";
            }

            return PreservedAnalyses::none(); // 返回 none 表示我们修改了 IR
        }
    };
}

// 注册插件
extern "C" LLVM_ATTRIBUTE_WEAK ::llvm::PassPluginLibraryInfo llvmGetPassPluginInfo() {
    return {
        LLVM_PLUGIN_API_VERSION, "MyPass", LLVM_VERSION_STRING,
        [](PassBuilder &PB) {
            // 关键：将 Pass 注册在 Pipeline 解析阶段
            PB.registerPipelineParsingCallback(
                [](StringRef Name, FunctionPassManager &FPM,
                   ArrayRef<PassBuilder::PipelineElement>) {
                    if (Name == "mypass") {
                        FPM.addPass(MyPass());
                        return true;
                    }
                    return false;
                });
        }
    };
}
