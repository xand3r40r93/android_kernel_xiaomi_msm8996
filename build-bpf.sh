#!/bin/bash
# Сборка ядра LineageOS 22.2 для Mi 5 (gemini): + uprobes (бэкпорт arm64 из 4.10), BPF_EVENTS, bpf_probe_read_user, KernelSU-Next v1.0.9
set -e
cd /root/gemini
export PATH=/root/proton-clang/proton-clang-20210522/bin:$PATH ARCH=arm64 SUBARCH=arm64
A=(O=out ARCH=arm64 CC="ccache clang" CROSS_COMPILE=aarch64-linux-gnu- CROSS_COMPILE_ARM32=arm-linux-gnueabi- CLANG_TRIPLE=aarch64-linux-gnu- AR=llvm-ar NM=llvm-nm OBJCOPY=llvm-objcopy OBJDUMP=llvm-objdump STRIP=llvm-strip READELF=llvm-readelf HOSTLDFLAGS=-B/usr/bin/)
mkdir -p out
make "${A[@]}" vendor/xiaomi/mi8996_defconfig vendor/xiaomi/gemini.config 2>&1 | grep -iE "error|invalid" || true
scripts/config --file out/.config --set-val LOCALVERSION "\"-perf-bpf\"" -e KSU -d KSU_KPROBES_HOOK -e FTRACE -e UPROBES -e UPROBE_EVENT -e BPF_EVENTS -e KPROBES -e KPROBE_EVENTS -e OVERLAY_FS
make "${A[@]}" olddefconfig 2>&1 | grep -iE "error|invalid" || true
grep -E "^CONFIG_(KSU|KSU_KPROBES_HOOK|UPROBES|UPROBE_EVENT|BPF_EVENTS|KPROBES)=" out/.config
make -j$(nproc) "${A[@]}" 2>&1 | grep -E "error:|Error [0-9]|undefined" | head -30 || true
ls -l out/arch/arm64/boot/
grep -c "bpf_probe_read_user\|arch_uprobe_analyze_insn" out/System.map
