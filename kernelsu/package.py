"""Build the passive KernelSU ZIP from a pinned Android NDK."""
import argparse
import hashlib
import io
import os
from pathlib import Path
import platform
import subprocess
import tempfile
import zipfile
import zlib

HERE = Path(__file__).resolve().parent
NDK_VERSION = "27.3.13750724"


def package(binary, output, dex=None):
    payload = binary.read_bytes()
    if len(payload) < 64 or payload[:6] != b"\x7fELF\x02\x01" or int.from_bytes(payload[18:20], "little") != 183:
        raise ValueError("expected a little-endian AArch64 ELF executable")
    if int.from_bytes(payload[16:18], "little") not in (2, 3):
        raise ValueError("expected an executable ELF, not an object file")
    files = {
        "module.prop": (0o644, (HERE / "module/module.prop").read_bytes().replace(b"\r\n", b"\n")),
        "customize.sh": (0o755, (HERE / "module/customize.sh").read_bytes().replace(b"\r\n", b"\n")),
        "skip_mount": (0o644, b""),
        "bin/freebuds-hid-bridge": (0o755, payload),
    }
    if dex is not None:
        stream = io.BytesIO()
        with zipfile.ZipFile(stream, "w") as jar:
            item = zipfile.ZipInfo("classes.dex")
            item.create_system = 3
            jar.writestr(item, dex.read_bytes())
        files["lib/web-backend.jar"] = (0o644, stream.getvalue())
        files["bin/auto-ctl"] = (0o755, (HERE / "module/bin/auto-ctl").read_bytes().replace(b"\r\n", b"\n"))
        for helper in ("bin/compat-ctl", "bin/prepare-rates", "bin/prepare-apps",
                       "service.sh", "post-fs-data.sh", "boot-completed.sh"):
            files[helper] = (0o755, (HERE / "module" / helper).read_bytes().replace(b"\r\n", b"\n"))
        files["bin/web-ctl"] = (0o755, (HERE / "module/bin/web-ctl").read_bytes().replace(b"\r\n", b"\n"))
        for name in ("index.html", "app.js", "style.css"):
            files["webroot/" + name] = (0o644, (HERE / "module/webroot" / name).read_bytes())
    output.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(output, "w") as archive:
        for name, (mode, data) in sorted(files.items()):
            item = zipfile.ZipInfo(name, (1980, 1, 1, 0, 0, 0))
            item.create_system = 3
            item.external_attr = (0o100000 | mode) << 16
            archive.writestr(item, data, compress_type=zipfile.ZIP_STORED)


def verify_release(archive_path, dex_bytes, elf_bytes):
    if (len(dex_bytes) < 112 or dex_bytes[:4] != b"dex\n" or not dex_bytes[4:7].isdigit()
            or dex_bytes[7] or int.from_bytes(dex_bytes[32:36], "little") != len(dex_bytes)
            or int.from_bytes(dex_bytes[36:40], "little") != 112
            or dex_bytes[40:44] != b"\x78\x56\x34\x12"
            or hashlib.sha1(dex_bytes[32:]).digest() != dex_bytes[12:32]
            or zlib.adler32(dex_bytes[12:]) != int.from_bytes(dex_bytes[8:12], "little")):
        raise ValueError("invalid DEX header, length, signature, or checksum")
    namespace = b"Lorg/freebuds/research/"
    if any(namespace + name + b";" not in dex_bytes for name in
           (b"WebBackend", b"RouteDiagnostic", b"NativePoseReport", b"PoseRelayClient", b"PlaybackDemand", b"RouteWake")):
        raise ValueError("WebUI entry classes missing from DEX")
    phoff = int.from_bytes(elf_bytes[32:40], "little")
    entsize = int.from_bytes(elf_bytes[54:56], "little")
    phnum = int.from_bytes(elf_bytes[56:58], "little")
    entry = int.from_bytes(elf_bytes[24:32], "little")
    if (not entry or entsize != 56 or not phnum or phoff < 64
            or phoff + entsize * phnum > len(elf_bytes)
            or not any(elf_bytes[i:i+4] == b"\1\0\0\0" and elf_bytes[i+4] & 1
                       for i in range(phoff, phoff + entsize * phnum, entsize))):
        raise ValueError("ELF executable load segments are missing or malformed")
    expected = {"module.prop", "customize.sh", "skip_mount", "service.sh", "post-fs-data.sh",
                "boot-completed.sh", "bin/freebuds-hid-bridge", "bin/auto-ctl", "bin/web-ctl",
                "bin/compat-ctl", "bin/prepare-rates", "bin/prepare-apps", "lib/web-backend.jar",
                "webroot/index.html", "webroot/app.js", "webroot/style.css"}
    with zipfile.ZipFile(archive_path) as outer:
        names = outer.namelist()
        if len(names) != len(set(names)) or set(names) != expected or outer.testzip() is not None:
            raise ValueError("unexpected ZIP layout or invalid member CRC")
        if any(not outer.getinfo(name).file_size for name in expected - {"skip_mount"}):
            raise ValueError("empty required ZIP member")
        if (outer.read("bin/freebuds-hid-bridge") != elf_bytes or
                outer.getinfo("bin/freebuds-hid-bridge").external_attr >> 16 & 0o111 != 0o111):
            raise ValueError("packaged ELF contents or executable mode differ")
        with zipfile.ZipFile(io.BytesIO(outer.read("lib/web-backend.jar"))) as jar:
            if jar.namelist() != ["classes.dex"] or jar.testzip() or jar.read("classes.dex") != dex_bytes:
                raise ValueError("packaged WebUI DEX differs from input")

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ndk", type=Path, default=os.getenv("ANDROID_NDK_HOME"))
    parser.add_argument("--output", type=Path, default=Path("dist/freebuds-hvs-headtracker.zip"))
    parser.add_argument("--web-dex", type=Path, required=True, help="Compiled no-APK WebUI backend dex")
    args = parser.parse_args()
    host = {"Linux": "linux-x86_64", "Darwin": "darwin-x86_64", "Windows": "windows-x86_64"}[platform.system()]
    if args.ndk is None:
        parser.error("specify --ndk or ANDROID_NDK_HOME")
    ndk = args.ndk.resolve()
    manifest = (ndk / "source.properties").read_text(encoding="utf-8")
    rev = dict(line.partition("=")[::2] for line in manifest.splitlines() if "=" in line)
    if not any(key.strip() == "Pkg.Revision" and value.strip() == NDK_VERSION for key, value in rev.items()):
        parser.error(f"NDK {NDK_VERSION} required")
    tools = ndk / "toolchains/llvm/prebuilt" / host / "bin"
    suffix = ".exe" if platform.system() == "Windows" else ""
    with tempfile.TemporaryDirectory(prefix="freebuds-ndk-") as tmp:
        binary = Path(tmp) / "freebuds-hid-bridge"
        subprocess.run([str(tools / ("clang" + suffix)), "--target=aarch64-linux-android28", "-std=c11",
                        "-O2", "-Wall", "-Wextra", "-ffile-prefix-map=" + str(HERE) + "=kernelsu", "-Wl,--build-id=none",
                        str(HERE / "native/bridge.c"), "-lm", "-o", str(binary)], check=True)
        args.output.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(prefix=".release-", dir=args.output.parent) as stage:
            candidate = Path(stage) / "module.zip"
            package(binary, candidate, args.web_dex)
            verify_release(candidate, args.web_dex.read_bytes(), binary.read_bytes())
            candidate.replace(args.output)


if __name__ == "__main__":
    main()
