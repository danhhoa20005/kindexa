#!/usr/bin/env python3
"""Kiểm tra toàn diện Android 15/16 16 KB page-size & ELF hardening cho thư viện native 64-bit (`HN-004`, `KX-17`).

Kiểm chứng đồng thời 3 tầng trên mọi thư viện `.so` 64-bit (`arm64-v8a`, `x86_64`, `riscv64` hoặc ELF64):
1. ELF `PT_LOAD` `p_align >= 0x4000` (`16384` B) và chia hết cho `16384`.
2. Đóng gói ZIP trong `.apk`: entry `.so` 64-bit bắt buộc không nén (`ZIP_STORED`) và có offset dữ liệu thực
   trong tệp APK chia hết cho `16384` (`data_offset % 0x4000 == 0`) để `dlopen` mmap trực tiếp từ APK.
   (Với `.aab` — gói trung gian trước khi Google Play / `bundletool` sinh split APK — ghi nhận `AAB_BUNDLE`
   và kiểm chặt ELF `PT_LOAD` + `PT_GNU_RELRO`).
3. Bảo mật nhị phân ELF (`PT_GNU_RELRO` + phát hiện `BIND_NOW` / `FULL_RELRO`).
"""

from __future__ import annotations

import argparse
import pathlib
import shutil
import struct
import sys
import tempfile
import zipfile
from dataclasses import dataclass

ELF_MAGIC = b"\x7fELF"
ELFCLASS32 = 1
ELFCLASS64 = 2
ELFDATA2LSB = 1
ELFDATA2MSB = 2
PT_LOAD = 1
PT_DYNAMIC = 2
PT_GNU_RELRO = 0x6474E552
PN_XNUM = 0xFFFF
MIN_ALIGN_BYTES = 16384  # 0x4000 (16 KB)

DT_NULL = 0
DT_NEEDED = 1
DT_PLTGOT = 3
DT_STRTAB = 5
DT_RELA = 7
DT_STRSZ = 10
DT_REL = 17
DT_JMPREL = 23
DT_BIND_NOW = 24
DT_INIT_ARRAY = 25
DT_FINI_ARRAY = 26
DT_FLAGS = 30
DT_PREINIT_ARRAY = 32
DT_RELR = 36
DT_FLAGS_1 = 0x6FFFFFFB
DF_BIND_NOW = 0x8
DF_1_NOW = 0x1

RELOC_OR_GOT_TAGS = {
    DT_NEEDED,
    DT_PLTGOT,
    DT_RELA,
    DT_REL,
    DT_JMPREL,
    DT_INIT_ARRAY,
    DT_FINI_ARRAY,
    DT_PREINIT_ARRAY,
    DT_RELR,
}

ZIP_LOCAL_HEADER_MAGIC = b"PK\x03\x04"

ARCH_NAMES = {
    3: "x86",
    40: "arm",
    62: "x86_64",
    183: "aarch64",
    243: "riscv",
}

ABIS_64BIT = {"arm64-v8a", "x86_64", "riscv64"}
ABIS_32BIT = {"armeabi-v7a", "armeabi", "x86", "mips"}


@dataclass(frozen=True)
class ZipEntryLayout:
    compress_type: int
    data_offset: int


@dataclass(frozen=True)
class ElfCheckResult:
    source: str
    abi: str
    library: str
    elf_class: int
    arch: str
    min_pt_load_align: int | None
    pt_load_aligns: tuple[int, ...]
    zip_alignment: str
    relro: str
    status: str
    detail: str


def infer_abi(path_str: str) -> str:
    parts = path_str.replace("\\", "/").split("/")
    for part in reversed(parts[:-1]):
        if part in ABIS_64BIT or part in ABIS_32BIT:
            return part
    return "unknown"


def read_zip_entry_layout(archive_path: pathlib.Path, info: zipfile.ZipInfo) -> ZipEntryLayout:
    with archive_path.open("rb") as fp:
        fp.seek(info.header_offset)
        local_hdr = fp.read(30)
        if len(local_hdr) < 30 or local_hdr[:4] != ZIP_LOCAL_HEADER_MAGIC:
            raise ValueError(f"Corrupt ZIP local file header for '{info.filename}'")
        fname_len, extra_len = struct.unpack_from("<HH", local_hdr, 26)
        data_offset = info.header_offset + 30 + fname_len + extra_len
    return ZipEntryLayout(compress_type=info.compress_type, data_offset=data_offset)


def _detect_bind_now(data: bytes, endian: str, dyn_offset: int, dyn_filesz: int) -> bool:
    if dyn_offset <= 0 or dyn_filesz < 16 or dyn_offset + dyn_filesz > len(data):
        return False
    pos = dyn_offset
    end = dyn_offset + dyn_filesz
    while pos + 16 <= end:
        d_tag, d_val = struct.unpack_from(f"{endian}qQ", data, pos)
        pos += 16
        if d_tag == DT_NULL:
            break
        if d_tag == DT_BIND_NOW:
            return True
        if d_tag == DT_FLAGS and (d_val & DF_BIND_NOW):
            return True
        if d_tag == DT_FLAGS_1 and (d_val & DF_1_NOW):
            return True
    return False


def _is_relocation_free_dart_aot_snapshot(
    data: bytes,
    endian: str,
    lib_name: str,
    phdrs: list[tuple[int, int, int, int, int]],
    dyn_offset: int,
    dyn_filesz: int,
) -> bool:
    """Detect Dart `gen_snapshot --snapshot_kind=app-aot-elf` (`libapp.so`), which emits no GOT/PLT/relocations."""
    if lib_name != "libapp.so" or dyn_offset <= 0 or dyn_filesz < 16 or dyn_offset + dyn_filesz > len(data):
        return False
    strtab_vaddr: int | None = None
    strtab_size: int = 0
    pos = dyn_offset
    end = dyn_offset + dyn_filesz
    while pos + 16 <= end:
        d_tag, d_val = struct.unpack_from(f"{endian}qQ", data, pos)
        pos += 16
        if d_tag == DT_NULL:
            break
        if d_tag in RELOC_OR_GOT_TAGS:
            return False
        if d_tag == DT_STRTAB:
            strtab_vaddr = d_val
        elif d_tag == DT_STRSZ:
            strtab_size = d_val
    if strtab_vaddr is None or strtab_size <= 0:
        return False
    for p_type, p_off, p_vaddr, p_filesz, _p_align in phdrs:
        if p_type == PT_LOAD and p_vaddr <= strtab_vaddr < p_vaddr + p_filesz:
            file_off = p_off + (strtab_vaddr - p_vaddr)
            end_off = min(len(data), file_off + strtab_size)
            strtab = data[file_off:end_off]
            return b"_kDartSnapshot" in strtab or b"_kDartVmSnapshot" in strtab
    return False


def parse_elf(
    data: bytes,
    source: str,
    member_path: str,
    *,
    zip_layout: ZipEntryLayout | None = None,
    enforce_apk_zip_align: bool = False,
    require_relro: bool = True,
) -> ElfCheckResult:
    abi = infer_abi(member_path)
    lib_name = pathlib.PurePosixPath(member_path.replace("\\", "/")).name

    if len(data) < 52 or data[:4] != ELF_MAGIC:
        return ElfCheckResult(
            source=source,
            abi=abi,
            library=lib_name,
            elf_class=0,
            arch="invalid",
            min_pt_load_align=None,
            pt_load_aligns=(),
            zip_alignment="-",
            relro="-",
            status="FAIL",
            detail="Not a valid ELF binary",
        )

    ei_class = data[4]
    ei_data = data[5]
    if ei_data == ELFDATA2LSB:
        endian = "<"
    elif ei_data == ELFDATA2MSB:
        endian = ">"
    else:
        return ElfCheckResult(
            source=source,
            abi=abi,
            library=lib_name,
            elf_class=ei_class,
            arch="unknown",
            min_pt_load_align=None,
            pt_load_aligns=(),
            zip_alignment="-",
            relro="-",
            status="FAIL",
            detail=f"Unsupported ELF endianness ({ei_data})",
        )

    e_machine = struct.unpack_from(f"{endian}H", data, 18)[0]
    arch = ARCH_NAMES.get(e_machine, f"machine({e_machine})")

    if ei_class == ELFCLASS32:
        if abi in ABIS_64BIT:
            return ElfCheckResult(
                source=source,
                abi=abi,
                library=lib_name,
                elf_class=32,
                arch=arch,
                min_pt_load_align=None,
                pt_load_aligns=(),
                zip_alignment="-",
                relro="-",
                status="FAIL",
                detail=f"32-bit ELF placed inside 64-bit ABI folder '{abi}'",
            )
        return ElfCheckResult(
            source=source,
            abi=abi,
            library=lib_name,
            elf_class=32,
            arch=arch,
            min_pt_load_align=None,
            pt_load_aligns=(),
            zip_alignment="SKIP",
            relro="SKIP",
            status="SKIP",
            detail="32-bit ABI (16 KB gate applies to 64-bit)",
        )

    if ei_class != ELFCLASS64 or len(data) < 64:
        return ElfCheckResult(
            source=source,
            abi=abi,
            library=lib_name,
            elf_class=ei_class,
            arch=arch,
            min_pt_load_align=None,
            pt_load_aligns=(),
            zip_alignment="-",
            relro="-",
            status="FAIL",
            detail=f"Unsupported or truncated ELF class ({ei_class})",
        )

    e_phoff = struct.unpack_from(f"{endian}Q", data, 32)[0]
    e_shoff = struct.unpack_from(f"{endian}Q", data, 40)[0]
    e_phentsize, e_phnum, _e_shentsize = struct.unpack_from(f"{endian}HHH", data, 54)

    if e_phnum == PN_XNUM and e_shoff != 0 and e_shoff + 64 <= len(data):
        e_phnum = struct.unpack_from(f"{endian}I", data, e_shoff + 44)[0]

    if e_phentsize < 56 or e_phoff == 0 or e_phnum == 0:
        return ElfCheckResult(
            source=source,
            abi=abi,
            library=lib_name,
            elf_class=64,
            arch=arch,
            min_pt_load_align=None,
            pt_load_aligns=(),
            zip_alignment="-",
            relro="-",
            status="FAIL",
            detail="Missing ELF64 program header table",
        )

    aligns: list[int] = []
    phdrs: list[tuple[int, int, int, int, int]] = []
    has_relro = False
    dyn_range: tuple[int, int] | None = None
    for i in range(e_phnum):
        ph_offset = e_phoff + i * e_phentsize
        if ph_offset + 56 > len(data):
            return ElfCheckResult(
                source=source,
                abi=abi,
                library=lib_name,
                elf_class=64,
                arch=arch,
                min_pt_load_align=None,
                pt_load_aligns=tuple(aligns),
                zip_alignment="-",
                relro="-",
                status="FAIL",
                detail=f"Truncated program header #{i}",
            )
        p_type, _p_flags, p_off, p_vaddr, _p_paddr, p_filesz, _p_memsz, p_align = struct.unpack_from(
            f"{endian}IIQQQQQQ",
            data,
            ph_offset,
        )
        phdrs.append((p_type, p_off, p_vaddr, p_filesz, p_align))
        if p_type == PT_LOAD:
            aligns.append(p_align)
        elif p_type == PT_GNU_RELRO:
            has_relro = True
        elif p_type == PT_DYNAMIC:
            dyn_range = (p_off, p_filesz)

    if not aligns:
        return ElfCheckResult(
            source=source,
            abi=abi,
            library=lib_name,
            elf_class=64,
            arch=arch,
            min_pt_load_align=None,
            pt_load_aligns=(),
            zip_alignment="-",
            relro="NONE",
            status="FAIL",
            detail="No PT_LOAD segments found",
        )

    min_align = min(aligns)
    aligned_ok = all(a >= MIN_ALIGN_BYTES and (a % MIN_ALIGN_BYTES == 0) for a in aligns)
    has_bind_now = _detect_bind_now(data, endian, dyn_range[0], dyn_range[1]) if dyn_range else False
    is_dart_aot_no_got = (
        not has_relro
        and dyn_range is not None
        and _is_relocation_free_dart_aot_snapshot(data, endian, lib_name, phdrs, dyn_range[0], dyn_range[1])
    )
    relro_label = (
        "FULL_RELRO"
        if (has_relro and has_bind_now)
        else ("PARTIAL_RELRO" if has_relro else ("DART_AOT_NO_GOT" if is_dart_aot_no_got else "NO_RELRO"))
    )

    zip_label = "RAW_SO"
    failures: list[str] = []
    if not aligned_ok:
        failures.append(f"PT_LOAD p_align min=0x{min_align:x} ({min_align} B) < 0x4000")

    if zip_layout is not None:
        if enforce_apk_zip_align:
            if zip_layout.compress_type != zipfile.ZIP_STORED:
                zip_label = f"COMPRESSED({zip_layout.compress_type})"
                failures.append(f"APK .so entry is compressed (method={zip_layout.compress_type}), must be ZIP_STORED")
            elif zip_layout.data_offset % MIN_ALIGN_BYTES != 0:
                zip_label = f"MISALIGNED(0x{zip_layout.data_offset:x})"
                failures.append(
                    f"APK .so ZIP data offset 0x{zip_layout.data_offset:x} not 16 KB aligned "
                    f"(mod=0x{zip_layout.data_offset % MIN_ALIGN_BYTES:x})"
                )
            else:
                zip_label = f"STORED@16KB(0x{zip_layout.data_offset:x})"
        else:
            zip_label = "AAB_BUNDLE"

    if require_relro and not has_relro and not is_dart_aot_no_got:
        failures.append("Missing PT_GNU_RELRO segment")

    if failures:
        return ElfCheckResult(
            source=source,
            abi=abi,
            library=lib_name,
            elf_class=64,
            arch=arch,
            min_pt_load_align=min_align,
            pt_load_aligns=tuple(aligns),
            zip_alignment=zip_label,
            relro=relro_label,
            status="FAIL",
            detail="; ".join(failures),
        )

    return ElfCheckResult(
        source=source,
        abi=abi,
        library=lib_name,
        elf_class=64,
        arch=arch,
        min_pt_load_align=min_align,
        pt_load_aligns=tuple(aligns),
        zip_alignment=zip_label,
        relro=relro_label,
        status="PASS",
        detail=f"{len(aligns)} PT_LOAD >= 16 KB, {zip_label}, {relro_label}",
    )


def inspect_target(target: pathlib.Path, *, require_relro: bool = True) -> list[ElfCheckResult]:
    results: list[ElfCheckResult] = []
    if not target.exists():
        raise FileNotFoundError(f"Target path does not exist: {target}")

    suffix = target.suffix.lower()
    if target.is_file() and suffix in {".apk", ".aab", ".zip"}:
        enforce_apk_zip = suffix == ".apk"
        with zipfile.ZipFile(target, "r") as zf:
            so_infos = sorted((info for info in zf.infolist() if info.filename.endswith(".so")), key=lambda x: x.filename)
            for info in so_infos:
                layout = read_zip_entry_layout(target, info)
                results.append(
                    parse_elf(
                        zf.read(info.filename),
                        source=target.name,
                        member_path=info.filename,
                        zip_layout=layout,
                        enforce_apk_zip_align=enforce_apk_zip,
                        require_relro=require_relro,
                    )
                )
    elif target.is_file() and suffix == ".so":
        results.append(
            parse_elf(
                target.read_bytes(),
                source=target.parent.name,
                member_path=str(target),
                require_relro=require_relro,
            )
        )
    elif target.is_dir():
        so_files = sorted(target.rglob("*.so"))
        for so_file in so_files:
            rel = so_file.relative_to(target).as_posix()
            results.append(
                parse_elf(
                    so_file.read_bytes(),
                    source=target.name,
                    member_path=rel,
                    require_relro=require_relro,
                )
            )
    else:
        raise ValueError(f"Unsupported target (expected .apk, .aab, .so, or directory): {target}")

    return results


def discover_default_targets(mobile_root: pathlib.Path) -> list[pathlib.Path]:
    candidates = [
        mobile_root / "build/app/outputs/flutter-apk/app-debug.apk",
        mobile_root / "build/app/outputs/flutter-apk/app-arm64-v8a-release.apk",
        mobile_root / "build/app/outputs/flutter-apk/app-x86_64-release.apk",
        mobile_root / "build/app/outputs/bundle/release/app-release.aab",
    ]
    found = [p for p in candidates if p.is_file()]
    if found:
        return found
    merged = mobile_root / "build/app/intermediates/merged_native_libs"
    if merged.is_dir():
        return [merged]
    return []


def format_align(value: int | None) -> str:
    if value is None:
        return "-"
    kb = value // 1024
    return f"0x{value:x} ({kb} KB)"


def print_table(results: list[ElfCheckResult]) -> None:
    headers = ("Source", "ABI", "Library", "Arch", "Min p_align", "ZIP Align", "RELRO", "Status", "Detail")
    rows = [
        (
            r.source,
            r.abi,
            r.library,
            r.arch,
            format_align(r.min_pt_load_align),
            r.zip_alignment,
            r.relro,
            r.status,
            r.detail,
        )
        for r in results
    ]
    widths = [len(h) for h in headers]
    for row in rows:
        for idx, cell in enumerate(row):
            widths[idx] = max(widths[idx], len(cell))

    def fmt_row(cols: tuple[str, ...]) -> str:
        return " | ".join(col.ljust(widths[i]) for i, col in enumerate(cols))

    print(fmt_row(headers))
    print("-+-".join("-" * w for w in widths))
    for row in rows:
        print(fmt_row(row))


def _build_synthetic_elf64(*, align: int, include_relro: bool, include_bind_now: bool) -> bytes:
    phdrs: list[bytes] = [
        struct.pack("<IIQQQQQQ", PT_LOAD, 5, 0, 0, 0, 256, 256, align),
    ]
    dyn_bytes = b""
    if include_relro:
        phdrs.append(struct.pack("<IIQQQQQQ", PT_GNU_RELRO, 4, 0, 0, 0, 64, 64, 1))
    if include_bind_now:
        dyn_bytes = struct.pack("<qQ", DT_FLAGS, DF_BIND_NOW) + struct.pack("<qQ", DT_NULL, 0)
        dyn_off = 64 + (len(phdrs) + 1) * 56
        phdrs.append(struct.pack("<IIQQQQQQ", PT_DYNAMIC, 6, dyn_off, 0, 0, len(dyn_bytes), len(dyn_bytes), 8))

    ehdr = bytearray(64)
    ehdr[0:4] = ELF_MAGIC
    ehdr[4] = ELFCLASS64
    ehdr[5] = ELFDATA2LSB
    ehdr[6] = 1
    struct.pack_into("<HHIQQQIHHHHHH", ehdr, 16, 3, 183, 1, 0, 64, 0, 0, 64, 56, len(phdrs), 0, 0, 0)
    return bytes(ehdr) + b"".join(phdrs) + dyn_bytes


def _write_apk_with_so(apk_path: pathlib.Path, member_name: str, payload: bytes, *, align_16k: bool, compress: bool) -> None:
    mode = zipfile.ZIP_DEFLATED if compress else zipfile.ZIP_STORED
    with zipfile.ZipFile(apk_path, "w") as zf:
        info = zipfile.ZipInfo(member_name)
        info.compress_type = mode
        fname_len = len(member_name.encode("utf-8"))
        if align_16k and not compress:
            base_end = 30 + fname_len
            pad_needed = (MIN_ALIGN_BYTES - (base_end % MIN_ALIGN_BYTES)) % MIN_ALIGN_BYTES
            info.extra = b"\x00" * pad_needed
        else:
            info.extra = b"\x00\x01"
        zf.writestr(info, payload, compress_type=mode)


def run_self_test() -> int:
    good_elf = _build_synthetic_elf64(align=MIN_ALIGN_BYTES, include_relro=True, include_bind_now=True)
    res_good = parse_elf(good_elf, "self", "lib/arm64-v8a/libapp.so")
    if res_good.status != "PASS" or res_good.relro != "FULL_RELRO":
        print(f"SELF-TEST FAIL: valid 16KB+FULL_RELRO ELF rejected: {res_good}", file=sys.stderr)
        return 1

    bad_align = _build_synthetic_elf64(align=4096, include_relro=True, include_bind_now=True)
    if parse_elf(bad_align, "self", "lib/arm64-v8a/libbad.so").status != "FAIL":
        print("SELF-TEST FAIL: 4KB PT_LOAD ELF was not rejected", file=sys.stderr)
        return 1

    no_relro = _build_synthetic_elf64(align=MIN_ALIGN_BYTES, include_relro=False, include_bind_now=False)
    if parse_elf(no_relro, "self", "lib/arm64-v8a/libnorelro.so").status != "FAIL":
        print("SELF-TEST FAIL: missing PT_GNU_RELRO ELF was not rejected", file=sys.stderr)
        return 1

    tmp = pathlib.Path(tempfile.mkdtemp(prefix="check_16kb_test_"))
    try:
        aligned_apk = tmp / "aligned.apk"
        _write_apk_with_so(aligned_apk, "lib/arm64-v8a/libapp.so", good_elf, align_16k=True, compress=False)
        apk_ok = inspect_target(aligned_apk)
        if len(apk_ok) != 1 or apk_ok[0].status != "PASS" or not apk_ok[0].zip_alignment.startswith("STORED@16KB"):
            print(f"SELF-TEST FAIL: 16KB ZIP-aligned APK rejected: {apk_ok}", file=sys.stderr)
            return 1

        unaligned_apk = tmp / "unaligned.apk"
        _write_apk_with_so(unaligned_apk, "lib/arm64-v8a/libapp.so", good_elf, align_16k=False, compress=False)
        apk_bad_offset = inspect_target(unaligned_apk)
        if apk_bad_offset[0].status != "FAIL" or "ZIP data offset" not in apk_bad_offset[0].detail:
            print(f"SELF-TEST FAIL: misaligned APK .so offset was not rejected: {apk_bad_offset}", file=sys.stderr)
            return 1

        compressed_apk = tmp / "compressed.apk"
        _write_apk_with_so(compressed_apk, "lib/arm64-v8a/libapp.so", good_elf, align_16k=False, compress=True)
        apk_bad_comp = inspect_target(compressed_apk)
        if apk_bad_comp[0].status != "FAIL" or "compressed" not in apk_bad_comp[0].detail:
            print(f"SELF-TEST FAIL: compressed APK .so entry was not rejected: {apk_bad_comp}", file=sys.stderr)
            return 1
    finally:
        shutil.rmtree(tmp, ignore_errors=True)

    print("PASS [check_16kb_elf --self-test]: 2/2 valid (ELF64+FULL_RELRO+APK 16KB ZIP offset) & 4/4 defect fixtures verified.")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Verify Android 64-bit ELF shared libraries have 16 KB PT_LOAD, 16 KB APK ZIP offset, and GNU_RELRO.",
    )
    parser.add_argument(
        "targets",
        nargs="*",
        help="Paths to .apk, .aab, .so, or directory containing .so files. Auto-discovers build outputs if omitted.",
    )
    parser.add_argument(
        "--allow-empty",
        action="store_true",
        help="Exit 0 even if no 64-bit ELF libraries are found.",
    )
    parser.add_argument(
        "--no-require-relro",
        action="store_true",
        help="Report RELRO status without failing on missing PT_GNU_RELRO.",
    )
    parser.add_argument(
        "--self-test",
        action="store_true",
        help="Run built-in ELF64, GNU_RELRO, and APK 16 KB ZIP offset self-tests.",
    )
    args = parser.parse_args(argv)

    if args.self_test:
        return run_self_test()

    script_mobile_root = pathlib.Path(__file__).resolve().parent.parent
    if args.targets:
        targets = [pathlib.Path(t) for t in args.targets]
    else:
        targets = discover_default_targets(script_mobile_root)
        if not targets:
            print(
                f"ERROR: No target paths supplied and no Android build outputs found under {script_mobile_root / 'build'}.",
                file=sys.stderr,
            )
            return 2

    require_relro = not args.no_require_relro
    all_results: list[ElfCheckResult] = []
    for target in targets:
        try:
            all_results.extend(inspect_target(target, require_relro=require_relro))
        except (FileNotFoundError, ValueError, zipfile.BadZipFile) as exc:
            print(f"ERROR: {exc}", file=sys.stderr)
            return 2

    if not all_results:
        msg = "No .so libraries found in specified targets."
        if args.allow_empty:
            print(f"WARN: {msg}")
            return 0
        print(f"ERROR: {msg}", file=sys.stderr)
        return 1

    print_table(all_results)

    checked_64 = [r for r in all_results if r.status in {"PASS", "FAIL"}]
    failures = [r for r in all_results if r.status == "FAIL"]
    skipped = [r for r in all_results if r.status == "SKIP"]

    print(
        f"\nSummary: {len(checked_64)} 64-bit libs checked, "
        f"{len(checked_64) - len(failures)} passed, {len(failures)} failed, "
        f"{len(skipped)} 32-bit skipped."
    )

    if not checked_64 and not args.allow_empty:
        print("ERROR: Zero 64-bit native libraries were inspected.", file=sys.stderr)
        return 1

    if failures:
        print("FAIL: One or more 64-bit native libraries failed 16 KB ELF/ZIP alignment or GNU_RELRO.", file=sys.stderr)
        return 1

    print("PASS: All 64-bit native libraries satisfy Android 15/16 16 KB ELF/ZIP alignment and GNU_RELRO.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
