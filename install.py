#!/usr/bin/env python3
"""Install system tools used by this Neovim configuration."""

from __future__ import annotations

import argparse
import os
import platform
import shutil
import subprocess
import sys
import tempfile
import urllib.request
from pathlib import Path


LINUX_PACKAGES = {
    "apt-get": [
        "neovim", "tmux", "fish", "git", "curl", "unzip", "gzip", "tar",
        "ripgrep", "fd-find", "make", "gcc", "g++", "pkg-config", "cmake",
        "nodejs", "npm", "golang-go", "rustc", "cargo", "lazygit",
    ],
    "dnf": [
        "neovim", "tmux", "fish", "git", "curl", "unzip", "gzip", "tar",
        "ripgrep", "fd-find", "make", "gcc", "gcc-c++", "pkgconf-pkg-config",
        "cmake", "nodejs", "npm", "golang", "rust", "cargo", "lazygit",
    ],
    "pacman": [
        "neovim", "tmux", "fish", "git", "curl", "unzip", "gzip", "tar",
        "ripgrep", "fd", "make", "gcc", "pkgconf", "cmake", "nodejs", "npm",
        "go", "rust", "lazygit",
    ],
    "zypper": [
        "neovim", "tmux", "fish", "git", "curl", "unzip", "gzip", "tar",
        "ripgrep", "fd", "make", "gcc", "gcc-c++", "pkg-config", "cmake",
        "nodejs", "npm", "go", "rust", "cargo", "lazygit",
    ],
    "apk": [
        "neovim", "tmux", "fish", "git", "curl", "unzip", "gzip", "tar",
        "ripgrep", "fd", "make", "gcc", "g++", "pkgconf", "cmake",
        "nodejs", "npm", "go", "rust", "cargo", "lazygit",
    ],
}

WINGET_PACKAGES = {
    "Neovim.Neovim": "nvim",
    "Git.Git": "git",
    "OpenJS.NodeJS.LTS": "node",
    "GoLang.Go": "go",
    "Rustlang.Rustup": "rustc",
    "JesseDuffield.lazygit": "lazygit",
    "Microsoft.DotNet.SDK.10": "dotnet",
    "MSYS2.MSYS2": None,
}


def run(command: list[str], dry_run: bool = False) -> None:
    print("+", subprocess.list2cmdline(command) if os.name == "nt" else " ".join(command))
    if not dry_run:
        subprocess.run(command, check=True)


def linux_install_commands(dry_run: bool) -> None:
    manager = next((name for name in LINUX_PACKAGES if shutil.which(name)), None)
    if manager is None:
        raise RuntimeError(
            "Unsupported Linux package manager. Supported: apt, dnf, pacman, zypper, apk."
        )

    packages = LINUX_PACKAGES[manager]
    if os.geteuid() == 0 or dry_run:
        privilege: list[str] = []
    elif shutil.which("sudo"):
        privilege = ["sudo"]
    else:
        raise RuntimeError("Package installation requires root or sudo privileges.")

    if manager == "apt-get":
        run(privilege + [manager, "update"], dry_run)
        run(privilege + [manager, "install", "-y", *packages], dry_run)
    elif manager == "dnf":
        run(privilege + [manager, "install", "-y", *packages], dry_run)
    elif manager == "pacman":
        run(privilege + [manager, "-S", "--needed", "--noconfirm", *packages], dry_run)
    elif manager == "zypper":
        run(privilege + [manager, "--non-interactive", "install", *packages], dry_run)
    else:
        run(privilege + [manager, "add", *packages], dry_run)


def mac_install_commands(dry_run: bool) -> None:
    if not shutil.which("brew") and not dry_run:
        raise RuntimeError("Homebrew is required on macOS. Install it from https://brew.sh/ first.")

    run(
        [
            "brew", "install", "neovim", "tmux", "fish", "git", "curl", "unzip",
            "gzip", "ripgrep", "fd", "make", "cmake", "pkg-config", "node",
            "go", "rust", "lazygit",
        ],
        dry_run,
    )
    run(["brew", "install", "--cask", "dotnet-sdk"], dry_run)


def find_msys2() -> Path | None:
    candidates = [
        Path("C:/msys64"),
        Path("C:/tools/msys64"),
        Path(os.environ.get("LOCALAPPDATA", "")) / "Programs" / "MSYS2",
    ]
    if os.environ.get("MSYS2_PATH"):
        candidates.insert(0, Path(os.environ["MSYS2_PATH"]))
    for candidate in candidates:
        if (candidate / "usr" / "bin" / "bash.exe").is_file():
            return candidate
    return None


def refresh_windows_path() -> None:
    import winreg

    paths = [os.environ.get("PATH", "")]
    for hive in (winreg.HKEY_LOCAL_MACHINE, winreg.HKEY_CURRENT_USER):
        try:
            with winreg.OpenKey(hive, r"Environment") as key:
                value, _ = winreg.QueryValueEx(key, "Path")
        except OSError:
            continue
        paths.append(os.path.expandvars(value))

    unique_paths: dict[str, str] = {}
    for entry in os.pathsep.join(paths).split(os.pathsep):
        if entry:
            unique_paths.setdefault(os.path.normcase(entry), entry)
    os.environ["PATH"] = os.pathsep.join(unique_paths.values())


def windows_install_commands(dry_run: bool) -> None:
    if not shutil.which("winget") and not dry_run:
        raise RuntimeError("winget is required on Windows. Install App Installer from Microsoft Store.")

    for package_id, executable in WINGET_PACKAGES.items():
        if package_id == "MSYS2.MSYS2" and find_msys2() and not dry_run:
            print("Already available: MSYS2")
            continue
        if executable and shutil.which(executable) and not dry_run:
            print(f"Already available: {executable}")
            continue
        run(
            [
                "winget", "install", "--id", package_id, "--exact", "--silent",
                "--accept-source-agreements", "--accept-package-agreements",
            ],
            dry_run,
        )

    if not dry_run:
        refresh_windows_path()

    if dry_run:
        msys_root = Path("C:/msys64")
    else:
        msys_root = find_msys2()
        if msys_root is None:
            raise RuntimeError(
                "MSYS2 was installed but its bash.exe was not found. Restart the terminal "
                "and rerun this script, or set MSYS2_PATH to its installation directory."
            )

    bash = msys_root / "usr" / "bin" / "bash.exe"
    run(
        [
            str(bash), "-lc",
            "pacman -S --needed --noconfirm tmux fish "
            "mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-make "
            "mingw-w64-ucrt-x86_64-cmake mingw-w64-ucrt-x86_64-pkgconf "
            "mingw-w64-ucrt-x86_64-ripgrep mingw-w64-ucrt-x86_64-fd",
        ],
        dry_run,
    )


def install_npm_tools(dry_run: bool) -> None:
    npm = shutil.which("npm")
    if not npm and not dry_run:
        print("Skipping npm tools: npm was not found.")
        return

    if os.name == "nt":
        prefix = Path(os.environ.get("APPDATA", Path.home())) / "npm"
    else:
        prefix = Path.home() / ".local"
    run(
        [npm or "npm", "install", "--global", "--prefix", str(prefix),
         "markdownlint-cli", "tree-sitter-cli"],
        dry_run,
    )


def install_linux_dotnet(dry_run: bool) -> None:
    if shutil.which("dotnet"):
        return
    install_dir = Path.home() / ".dotnet"
    if (install_dir / "dotnet").is_file():
        os.environ["PATH"] = os.pathsep.join(
            [str(install_dir), str(install_dir / "tools"), os.environ.get("PATH", "")]
        )
        return

    command = [
        "bash", "<downloaded dotnet-install.sh>", "--channel", "10.0",
        "--install-dir", str(install_dir),
    ]
    if dry_run:
        run(command, dry_run)
    else:
        bash = shutil.which("bash")
        if not bash:
            raise RuntimeError("bash is required to install the .NET SDK.")
        with tempfile.TemporaryDirectory(prefix="dotnet-install-") as temp_dir:
            script = Path(temp_dir) / "dotnet-install.sh"
            with urllib.request.urlopen("https://dot.net/v1/dotnet-install.sh", timeout=30) as response:
                script.write_bytes(response.read())
            run([bash, str(script), "--channel", "10.0", "--install-dir", str(install_dir)])

    tool_paths = [str(install_dir), str(install_dir / "tools")]
    os.environ["PATH"] = os.pathsep.join(tool_paths + [os.environ.get("PATH", "")])


def install_csharpier(dry_run: bool) -> None:
    dotnet = shutil.which("dotnet")
    if not dotnet and platform.system() == "Linux" and (Path.home() / ".dotnet" / "dotnet").is_file():
        dotnet = str(Path.home() / ".dotnet" / "dotnet")
    if not dotnet and not dry_run:
        print(
            "Skipping CSharpier: install the .NET SDK to use the configured C# "
            "formatter and easy-dotnet plugin."
        )
        return

    if dotnet and not dry_run:
        installed = subprocess.run(
            [dotnet, "tool", "list", "--global"],
            check=True,
            capture_output=True,
            text=True,
        ).stdout
        if "csharpier" in installed.lower():
            print("Already available: CSharpier")
            return

    run([dotnet or "dotnet", "tool", "install", "--global", "csharpier"], dry_run)


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Install tmux, fish, Neovim, and external tools used by this config."
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Print the commands without installing anything.",
    )
    args = parser.parse_args()

    system = platform.system()
    try:
        if system == "Linux":
            linux_install_commands(args.dry_run)
            install_linux_dotnet(args.dry_run)
        elif system == "Darwin":
            mac_install_commands(args.dry_run)
        elif system == "Windows":
            windows_install_commands(args.dry_run)
        else:
            raise RuntimeError(f"Unsupported operating system: {system}")

        install_npm_tools(args.dry_run)
        install_csharpier(args.dry_run)
    except (OSError, subprocess.CalledProcessError, RuntimeError) as error:
        print(f"Installation failed: {error}", file=sys.stderr)
        return 1

    if os.name == "nt":
        print("tmux and fish are installed in MSYS2; use an MSYS2 terminal to run them.")
    print("Mason installs the configured LSP servers and Go debugger when Neovim starts.")
    if os.name != "nt":
        print("Add ~/.local/bin to PATH if markdownlint or tree-sitter is not found.")
        print("Add ~/.dotnet/tools to PATH if CSharpier is not found.")
    else:
        print("Ensure %APPDATA%\\npm and %USERPROFILE%\\.dotnet\\tools are on PATH.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
