#!/usr/bin/env python3
"""Validate the n9_build_design skills repository.

Checks: skill structure + frontmatter, reference paths, template artifacts, shell syntax,
redistribution hygiene, and required repo docs. Exit 0 = OK, 1 = errors.
"""
from __future__ import annotations

import re
import struct
import subprocess
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILLS_DIR = ROOT / ".opencode" / "skills"
SKILL_IDS = ["n9-build", "n9-design"]

errors: list[str] = []
warnings: list[str] = []


def err(msg: str) -> None:
    errors.append(msg)


def warn(msg: str) -> None:
    warnings.append(msg)


def rel(p: Path) -> str:
    try:
        return str(p.relative_to(ROOT))
    except ValueError:
        return str(p)


def check_frontmatter(skill_id: str) -> tuple[str, str, str]:
    skill_file = SKILLS_DIR / skill_id / "SKILL.md"
    if not skill_file.is_file():
        err(f"missing {rel(skill_file)}")
        return "", "", ""
    text = skill_file.read_text(encoding="utf-8")
    if not text.startswith("---\n"):
        err(f"{rel(skill_file)}: missing YAML frontmatter")
        return "", "", ""
    try:
        _, fm, body = text.split("---\n", 2)
    except ValueError:
        err(f"{rel(skill_file)}: malformed frontmatter")
        return "", "", ""
    name = re.search(r"^name:\s*(.+)$", fm, re.M)
    desc = re.search(r"^description:\s*(.+)$", fm, re.M)
    ver = re.search(r'^\s+version:\s*"?([^"\n]+)"?\s*$', fm, re.M)
    if not name:
        err(f"{rel(skill_file)}: frontmatter missing 'name'")
    if not desc or len(desc.group(1).strip()) < 40:
        err(f"{rel(skill_file)}: frontmatter missing/short 'description'")
    if not ver:
        warn(f"{rel(skill_file)}: no metadata.version")
    lines = body.count("\n") + 1
    if lines > 500:
        warn(f"{rel(skill_file)}: body is {lines} lines (>500) — consider moving detail to references/")
    return (name.group(1).strip() if name else ""), (desc.group(1).strip() if desc else ""), \
           (ver.group(1).strip() if ver else "")


def check_references(skill_id: str, body: str) -> None:
    skill_dir = SKILLS_DIR / skill_id
    siblings = [SKILLS_DIR / s for s in SKILL_IDS if s != skill_id]
    refs = set(re.findall(r"references/[A-Za-z0-9._/-]+\.(?:md|sh|png|txt)", body))
    for r in sorted(refs):
        if (skill_dir / r).is_file():
            continue
        if any((sib / r).is_file() for sib in siblings):
            continue
        err(f"{skill_id}/SKILL.md references missing file: {r}")
    referenced_names = {Path(r).name for r in refs}
    ref_dir = skill_dir / "references"
    if ref_dir.is_dir():
        for f in sorted(ref_dir.iterdir()):
            if f.is_file() and f.name not in referenced_names:
                warn(f"{skill_id}: reference file not mentioned in SKILL.md: {f.name}")


def check_template() -> None:
    tdir = SKILLS_DIR / "n9-build" / "templates" / "hello-qt5"
    required = ["hello-qt5.pro", "main.cpp", "main.qml", "qml.qrc", "hello-qt5.desktop",
                "hello-qt580.png", "README.md"]
    for name in required:
        if not (tdir / name).is_file():
            err(f"template missing: {rel(tdir / name)}")
    qrc = tdir / "qml.qrc"
    if qrc.is_file():
        try:
            tree = ET.parse(qrc)
            for f in tree.findall(".//file"):
                target = tdir / (f.text or "").strip()
                if not target.is_file():
                    err(f"qml.qrc lists missing file: {f.text}")
        except ET.ParseError as e:
            err(f"qml.qrc invalid XML: {e}")
    png = tdir / "hello-qt580.png"
    if png.is_file():
        data = png.read_bytes()
        if data[:8] != b"\x89PNG\r\n\x1a\n":
            err("template icon is not a PNG")
        else:
            w, h = struct.unpack(">II", data[16:24])
            if (w, h) != (80, 80):
                err(f"template icon must be 80x80, got {w}x{h}")
    pro = (tdir / "hello-qt5.pro").read_text(encoding="utf-8") if (tdir / "hello-qt5.pro").is_file() else ""
    if "qtquickcompiler" not in pro:
        err("hello-qt5.pro must enable qtquickcompiler")
    qml = (tdir / "main.qml").read_text(encoding="utf-8") if (tdir / "main.qml").is_file() else ""
    if "import com.nokia.meego 2.0" not in qml:
        err("main.qml must import com.nokia.meego 2.0")
    desktop = (tdir / "hello-qt5.desktop").read_text(encoding="utf-8") if (tdir / "hello-qt5.desktop").is_file() else ""
    for key in ("Exec=/opt/hello-qt5/bin/hello-qt5", "Icon=/usr/share/icons/hicolor/80x80/apps/hello-qt580.png"):
        if key not in desktop:
            err(f"hello-qt5.desktop missing: {key}")


def check_shell_scripts() -> None:
    scripts = list(ROOT.glob("*.sh")) + list(ROOT.glob("scripts/*.sh")) + \
              list(SKILLS_DIR.glob("*/scripts/*.sh"))
    for s in scripts:
        r = subprocess.run(["bash", "-n", str(s)], capture_output=True, text=True)
        if r.returncode != 0:
            err(f"bash -n failed for {rel(s)}: {r.stderr.strip()}")
    pkg = SKILLS_DIR / "n9-build" / "scripts" / "package-deb.sh"
    if not pkg.is_file():
        err("missing n9-build/scripts/package-deb.sh")
    elif not (pkg.stat().st_mode & 0o111):
        err("package-deb.sh is not executable")


def check_hygiene() -> None:
    forbidden_ext = {".ttf", ".otf", ".woff", ".woff2", ".ai", ".ait", ".psd", ".pdf", ".deb",
                     ".bin", ".firmware", ".sis", ".sisx"}
    banned_names = {".DS_Store", "Thumbs.db"}
    text_ext = {".md", ".sh", ".py", ".yml", ".yaml", ".txt", ".pro", ".qml", ".qrc", ".desktop"}
    bad_abs = "/" + "Users/"          # built at runtime so this file doesn't match itself
    bad_me = "its" + "martin"
    for p in ROOT.rglob("*"):
        relp = p.relative_to(ROOT)
        if relp.parts[0] in (".git", "scripts") or p.is_dir():
            continue
        if p.name in banned_names:
            err(f"stray OS file: {rel(p)}")
        if p.suffix.lower() in forbidden_ext:
            err(f"binary/Nokia asset should not be committed: {rel(p)}")
        if p.suffix in text_ext and not p.is_symlink():
            try:
                t = p.read_text(encoding="utf-8", errors="ignore")
            except OSError:
                continue
            if bad_abs in t:
                err(f"absolute user path found in {rel(p)}")
            if bad_me in t:
                err(f"personal path/name found in {rel(p)}")


def check_docs() -> None:
    for rel_path in ["README.md", "LICENSE", "AGENTS.md", "CONTRIBUTING.md", "install.sh",
                     "docs/n9-meego-development-guide.md", "docs/n9-2026-resources.md",
                     "docs/n9-porting-assessment-prompt.md", "docs/meego-bb7-porting-prompt.md"]:
        if not (ROOT / rel_path).is_file():
            err(f"missing repo file: {rel_path}")
    for link in [".claude/skills", ".agents/skills"]:
        p = ROOT / link
        if not p.is_symlink():
            warn(f"compatibility symlink missing: {link}")
        elif not p.resolve().is_dir():
            err(f"broken symlink: {link}")
    if not (ROOT / "install.sh").is_file() or not ((ROOT / "install.sh").stat().st_mode & 0o111):
        err("install.sh missing or not executable")


def main() -> int:
    print(f"Validating {ROOT.name} …")
    for sid in SKILL_IDS:
        name, desc, ver = check_frontmatter(sid)
        print(f"  skill {sid}: {name or '?'} v{ver or '?'} — {len(desc)} chars description")
    for sid in SKILL_IDS:
        f = SKILLS_DIR / sid / "SKILL.md"
        if f.is_file():
            body = f.read_text(encoding="utf-8").split("---\n", 2)[-1]
            check_references(sid, body)
    check_template()
    check_shell_scripts()
    check_hygiene()
    check_docs()
    for w in warnings:
        print(f"  warning: {w}")
    if errors:
        print(f"\nFAILED — {len(errors)} error(s):")
        for e in errors:
            print(f"  error: {e}")
        return 1
    print(f"\nOK — {len(SKILL_IDS)} skills, {len(warnings)} warning(s), 0 errors.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
