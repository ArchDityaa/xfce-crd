#!/usr/bin/env python3
"""Set satu properti xfconf pada backing store XML system-wide.

Pola build-time xfce-crd: sesi XFCE belum berjalan saat setup, jadi
properti xfconf ditulis langsung ke file XML di
/etc/xdg/xfce4/xfconf/xfce-perchannel-xml/ (XDG_CONFIG_DIRS default).
xfconfd membaca file ini saat sesi start; hasilnya identik dengan
`xfconf-query ... -s <value>` yang dijalankan di dalam sesi — termasuk
nilai yang terbaca ulang oleh xfconf-query live.

File distro yang sudah ada di-edit di tempat (properti lain tetap),
jadi default bawaan Ubuntu tidak hilang.

Usage:
  xfconf-set.py [--check] <channel> <prop/path> <type> <value>

  type: bool | int | uint64 | double | string

  --check: verifikasi tanpa menulis — exit 0 bila properti ada dan
  nilainya cocok, exit 1 bila tidak. (Readback order-agnostic: tidak
  bergantung urutan atribut di XML.)

Contoh:
  xfconf-set.py xfwm4 general/use_compositing bool false
  xfconf-set.py xsettings Net/ThemeName string Adwaita-dark
  xfconf-set.py --check xfwm4 general/use_compositing bool false
"""

import sys
import xml.etree.ElementTree as ET
from pathlib import Path

BASE = Path("/etc/xdg/xfce4/xfconf/xfce-perchannel-xml")
TYPES = ("bool", "int", "uint64", "double", "string")


def fail(msg: str) -> int:
    print(f"[FAIL] {msg}", file=sys.stderr)
    return 1


def find_leaf(root, segs):
    node = root
    for seg in segs[:-1]:
        node = node.find(f"./property[@name='{seg}']")
        if node is None:
            return None
    return node.find(f"./property[@name='{segs[-1]}']")


def main() -> int:
    argv = sys.argv[1:]
    check = False
    if argv and argv[0] == "--check":
        check = True
        argv = argv[1:]
    if len(argv) != 4:
        print(__doc__, file=sys.stderr)
        return 2
    channel, prop_path, ptype, value = argv

    if not channel or "/" in channel or "." in channel:
        return fail(f"nama channel tidak valid: {channel!r}")
    segs = [s for s in prop_path.strip("/").split("/") if s]
    if not segs or any(s in ("", ".", "..") for s in segs):
        return fail(f"path properti tidak valid: {prop_path!r}")
    if ptype not in TYPES:
        return fail(f"type tidak dikenal: {ptype!r} (pilihan: {', '.join(TYPES)})")
    if ptype == "bool":
        value = value.strip().lower()
        if value not in ("true", "false"):
            return fail(f"nilai bool harus true/false, dapat: {value!r}")

    path = BASE / f"{channel}.xml"

    if check:
        if not path.exists():
            return fail(f"--check: {path} tidak ada")
        try:
            root = ET.parse(path).getroot()
        except ET.ParseError as exc:
            return fail(f"XML {path} rusak: {exc}")
        leaf = find_leaf(root, segs)
        if leaf is None:
            return fail(f"--check: {channel}/{prop_path} tidak ditemukan")
        got_type = leaf.get("type")
        got_value = (leaf.get("value") or "").strip().lower() if ptype == "bool" \
            else leaf.get("value")
        if got_type != ptype or got_value != value:
            return fail(
                f"--check: {channel}/{prop_path} = {got_value!r} ({got_type}), "
                f"harusnya {value!r} ({ptype})"
            )
        print(f"[OK] --check {channel}/{prop_path} = {value} ({ptype})")
        return 0

    if path.exists():
        try:
            tree = ET.parse(path)
        except ET.ParseError as exc:
            return fail(f"XML {path} rusak: {exc}")
        root = tree.getroot()
    else:
        root = ET.Element("channel", {"name": channel, "version": "1.0"})
        tree = ET.ElementTree(root)

    if root.tag != "channel" or root.get("name") != channel:
        return fail(f"root {path} bukan channel '{channel}'")

    node = root
    for seg in segs[:-1]:
        nxt = node.find(f"./property[@name='{seg}']")
        if nxt is None:
            nxt = ET.SubElement(node, "property", {"name": seg, "type": "empty"})
        node = nxt

    leaf = node.find(f"./property[@name='{segs[-1]}']")
    if leaf is None:
        leaf = ET.SubElement(node, "property", {"name": segs[-1], "type": ptype})
    leaf.set("type", ptype)
    leaf.set("value", value)

    path.parent.mkdir(parents=True, exist_ok=True)
    ET.indent(tree, space="  ")
    tree.write(path, encoding="UTF-8", xml_declaration=True)

    print(f"[OK] {channel}/{prop_path} = {value} ({ptype}) -> {path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
