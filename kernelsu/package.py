"""Build the passive KernelSU ZIP from a pinned Android NDK."""
import argparse
import io
import os
from pathlib import Path
import platform
import subprocess
import tempfile
import zipfile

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


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ndk", type=Path, default=os.getenv("ANDROID_NDK_HOME"))
    parser.add_argument("--output", type=Path, default=Path("dist/freebuds-hvs-headtracker.zip"))
    parser.add_argument("--web-dex", type=Path, help="Compiled no-APK WebUI backend dex")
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
        package(binary, args.output, args.web_dex)


if __name__ == "__main__":
    main()
