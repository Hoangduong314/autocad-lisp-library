#!/usr/bin/env python3
"""Sinh bảng tra cứu LISP AutoCAD từ nội dung thư viện.

Nguồn dữ liệu:
  - Quét các file *.lsp, *.vlx, *.fas, *.scr trong thư mục gốc và Favorite/
  - TRA_CUU_LISP_AUTOCAD.csv là nơi lưu mô tả + phân loại (sửa tay bằng Excel được)

Đầu ra (ghi đè mỗi lần chạy):
  - TRA_CUU_LISP_AUTOCAD.csv
  - TRA_CUU_LISP_AUTOCAD.html   (từ tools/template.html)
  - DANH_SACH_LISP_AUTOCAD.md

Cách dùng:  python tools/build_catalog.py
"""
from __future__ import annotations

import csv
import datetime
import json
import os
import re
import sys
import urllib.parse

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CSV_PATH = os.path.join(ROOT, "TRA_CUU_LISP_AUTOCAD.csv")
HTML_PATH = os.path.join(ROOT, "TRA_CUU_LISP_AUTOCAD.html")
MD_PATH = os.path.join(ROOT, "DANH_SACH_LISP_AUTOCAD.md")
TEMPLATE_PATH = os.path.join(ROOT, "tools", "template.html")

EXTS = (".lsp", ".vlx", ".fas", ".scr")
HEADER = ["STT", "Phím Tắt / Lệnh", "Tên File Lisp", "Đường Dẫn", "Phân Loại", "Tính Năng Chi Tiết"]

CATEGORY_ORDER = [
    "Block",
    "Dimension & Leader",
    "Text & Font",
    "Hatch (Mặt cắt)",
    "Polyline & Hình học",
    "Layer & Hiển thị",
    "In ấn tự động",
    "Trắc địa & Tọa độ",
    "Kiến trúc - Kết cấu",
    "Đánh số tự động",
    "Dọn dẹp & Tối ưu",
    "Hình học 2D/3D",
    "Tiện ích vẽ nhanh",
    "Tiện ích khác",
]

# Gợi ý phân loại cho file mới (theo tên file + mô tả); chỉ dùng khi chưa có trong CSV
CATEGORY_HINTS = [
    ("Hatch (Mặt cắt)", ["hatch", "hach", "bhatch", "mặt cắt"]),
    ("Block", ["block", "blk", "att", "insert", "thuộc tính"]),
    ("Dimension & Leader", ["dim", "leader", "mleader", "kích thước", "dimstyle"]),
    ("Text & Font", ["text", "txt", "font", "arial", "vni", "unicode", "style", "chữ"]),
    ("Layer & Hiển thị", ["layer", "lay", "bylayer"]),
    ("In ấn tự động", ["plot", "print", "in ", "khung tên", "sheet"]),
    ("Trắc địa & Tọa độ", ["toa do", "tọa độ", "vn2000", "td", "elev", "tọa"]),
    ("Đánh số tự động", ["number", "numinc", "đánh số"]),
    ("Dọn dẹp & Tối ưu", ["purge", "delete", "xóa", "dọn", "virus", "audit"]),
    ("Polyline & Hình học", ["poly", "pline", "circle", "line", "offset", "curve", "ellipse", "hình học"]),
]
CMD_RE = re.compile(r"\(\s*defun\s+c:([^\s();]+)", re.I)
AUTO_COMMENT_RE = re.compile(r"^\s*;+\s*([A-Za-z0-9_].*)$")
NOISE_WORDS = ("free lisp", "download", "cadviet", "http", "www.", "doing", "this lisp", "written by", "copyright")


def command_name(raw: str) -> str:
    """Bỏ mysql/khớp ngoặc thừa và viết hoa lệnh."""
    raw = raw.strip().strip('"').strip()
    raw = raw.rstrip("\\")
    return raw


def extract_commands(text: str) -> list[str]:
    seen, out = set(), []
    for m in CMD_RE.finditer(text):
        c = command_name(m.group(1))
        if c and c.lower() not in seen:
            seen.add(c.lower())
            out.append(c)
    return out


def extract_header_desc(text: str) -> str:
    """Lấy dòng chú thích đầu file làm mô tả cho lisp mới."""
    lines = text.splitlines()[:30]
    for line in lines:
        m = AUTO_COMMENT_RE.match(line)
        if not m:
            continue
        body = re.sub(r"^[-*•\s]+", "", m.group(1)).strip()
        if len(body) < 12:
            continue
        low = body.lower()
        if low.endswith((".lsp", ".vlx", ".fas", ".scr")):
            continue
        if low.startswith(("lenh", "lệnh", "command", "c:")):
            continue
        if any(w in low for w in NOISE_WORDS):
            continue
        if body.count("=") > 3 or body.count("-") > 3:
            continue
        return body[:220].rstrip()
    return "Tiện ích biên tập bản vẽ AutoCAD."


def guess_category(name: str, desc: str) -> str:
    hay = f"{name} {desc}".lower()
    for cat, kws in CATEGORY_HINTS:
        for kw in kws:
            if kw in hay:
                return cat
    return "Tiện ích khác"


def scan_files():
    found = []
    for sub in ("", "Favorite"):
        d = os.path.join(ROOT, sub)
        if not os.path.isdir(d):
            continue
        for f in sorted(os.listdir(d)):
            p = os.path.join(d, f)
            if not os.path.isfile(p) or not f.lower().endswith(EXTS):
                continue
            rel = f if not sub else f"{sub}/{f}"
            text = ""
            if f.lower().endswith((".lsp", ".scr")):
                with open(p, "rb") as fh:
                    text = fh.read().decode("utf-8", "replace")
            found.append(
                {
                    "path": rel,
                    "name": f,
                    "ext": os.path.splitext(f)[1][1:].upper(),
                    "commands": extract_commands(text),
                    "header_desc": extract_header_desc(text),
                }
            )
    return found


def load_csv():
    if not os.path.exists(CSV_PATH):
        return []
    with open(CSV_PATH, newline="", encoding="utf-8-sig") as fh:
        rows = list(csv.DictReader(fh))
    out = []
    for r in rows:
        if not (r.get("Tên File Lisp") or "").strip():
            continue
        out.append({k: (r.get(k) or "").strip() for k in HEADER})
    return out


def resolve_path(path_hint: str, files: list[dict]) -> str | None:
    """CSV lưu đường dẫn cũ (có thể thiếu Favorite/) -> tìm path thật."""
    hint = path_hint.replace("\\", "/").strip("/")
    paths = {f["path"] for f in files}
    if hint in paths:
        return hint
    base = os.path.basename(hint).lower()
    matches = [f["path"] for f in files if f["name"].lower() == base]
    if len(matches) == 1:
        return matches[0]
    return None


def display_commands(row_cmd: str, actual: list[str], ext: str) -> str:
    """Ưu tiên lệnh thật khai báo trong code (defun c:xxx)."""
    row_cmd = (row_cmd or "").strip()
    if ext != "LSP" or not actual:
        return row_cmd
    actual_low = {c.lower() for c in actual}
    if row_cmd and row_cmd.lower() in actual_low:
        return row_cmd
    if len(actual) == 1:
        return actual[0]
    return " / ".join(actual[:4])


def build_rows(files: list[dict], prev_rows: list[dict]):
    by_name = {}
    for f in files:
        by_name.setdefault(f["name"].lower(), []).append(f)

    used = set()
    rows = []
    # Giữ mô tả/phân loại đã có; sửa đường dẫn + lệnh theo quét thực tế
    for r in prev_rows:
        real = resolve_path(r["Đường Dẫn"] or r["Tên File Lisp"], files)
        if real is None:
            print(f"  [bỏ] không còn file: {r['Tên File Lisp']}")
            continue
        f = next(x for x in files if x["path"] == real)
        r["Tên File Lisp"] = f["name"]
        r["Đường Dẫn"] = f["path"]
        r["Phím Tắt / Lệnh"] = display_commands(r["Phím Tắt / Lệnh"], f["commands"], f["ext"])
        if not r["Phân Loại"]:
            r["Phân Loại"] = guess_category(f["name"], r["Tính Năng Chi Tiết"])
        used.add(f["path"])
        rows.append(r)

    # File mới chưa có trong CSV
    for f in files:
        if f["path"] in used:
            continue
        desc = f["header_desc"]
        rows.append(
            {
                "STT": "",
                "Phím Tắt / Lệnh": display_commands("", f["commands"], f["ext"]),
                "Tên File Lisp": f["name"],
                "Đường Dẫn": f["path"],
                "Phân Loại": guess_category(f["name"], desc),
                "Tính Năng Chi Tiết": desc,
            }
        )
        print(f"  [mới] {f['path']} -> {guess_category(f['name'], desc)}")

    order = {c: i for i, c in enumerate(CATEGORY_ORDER)}

    def sort_key(item):
        idx, r = item
        return (order.get(r["Phân Loại"], len(order)), idx)

    rows = [r for _, r in sorted(enumerate(rows), key=sort_key)]
    for i, r in enumerate(rows, 1):
        r["STT"] = str(i)
    return rows


def slugify(text: str) -> str:
    """Slug kiểu GitHub: bỏ dấu câu, mỗi khoảng trắng thành một '-'."""
    s = text.strip().lower()
    s = re.sub(r"[^\w\s-]", "", s, flags=re.UNICODE)
    return s.replace(" ", "-")


def write_csv(rows):
    with open(CSV_PATH, "w", newline="", encoding="utf-8-sig") as fh:
        w = csv.DictWriter(fh, fieldnames=HEADER, lineterminator="\n")
        w.writeheader()
        w.writerows(rows)


def rel_link(path: str) -> str:
    return urllib.parse.quote(path)


def write_md(rows):
    today = datetime.date.today().strftime("%d/%m/%Y")
    cats = {}
    for r in rows:
        cats.setdefault(r["Phân Loại"], []).append(r)
    lines = [
        "# ⚡ BẢNG TRA CỨU LISP AUTOCAD & PHÍM TẮT",
        "",
        f"> {len(rows)} tiện ích · tự sinh lúc {today} — đừng sửa tay, sửa `TRA_CUU_LISP_AUTOCAD.csv` rồi chạy `python tools/build_catalog.py`.",
        f"> Bảng tra cứu trực quan (tìm kiếm, copy lệnh, tải từng file): [`TRA_CUU_LISP_AUTOCAD.html`](TRA_CUU_LISP_AUTOCAD.html) · [CSV cho Excel](TRA_CUU_LISP_AUTOCAD.csv)",
        "",
        "**Cách cài:** `APPLOAD` (hoặc kéo thả file vào AutoCAD) → chọn file `.lsp` / `.vlx` / `.fas`. Muốn tự nạp mỗi lần mở CAD: `APPLOAD` → *Startup Suite*.",
        "",
        "## Mục lục",
        "",
    ]
    order = {c: i for i, c in enumerate(CATEGORY_ORDER)}
    for c in sorted(cats, key=lambda x: (order.get(x, len(order)), x)):
        lines.append(f"- [{c} ({len(cats[c])})](#{slugify(c)})")
    for c, items in cats.items():
        lines += ["", f"## {c}", "", "| Lệnh | Tệp | Mô tả |", "|---|---|---|"]
        for r in items:
            cmd = r["Phím Tắt / Lệnh"].replace("|", "\\|")
            md_link = f"[{r['Tên File Lisp']}]({rel_link(r['Đường Dẫn'])})"
            lines.append(f"| {('`' + cmd + '`') if cmd else '(tự chạy)'} | {md_link} | {r['Tính Năng Chi Tiết']} |")
    lines.append("")
    with open(MD_PATH, "w", encoding="utf-8", newline="\n") as fh:
        fh.write("\n".join(lines))


def write_html(rows):
    with open(TEMPLATE_PATH, encoding="utf-8") as fh:
        tpl = fh.read()
    items = [
        {
            "name": r["Tên File Lisp"],
            "path": r["Đường Dẫn"],
            "cmd": r["Phím Tắt / Lệnh"],
            "category": r["Phân Loại"],
            "desc": r["Tính Năng Chi Tiết"],
            "ext": os.path.splitext(r["Tên File Lisp"])[1][1:].upper(),
        }
        for r in rows
    ]
    items_js = json.dumps(items, ensure_ascii=False).replace("</", "<\\/")
    out = tpl.replace("/*__ITEMS__*/[]", items_js).replace("__TOTAL__", str(len(items)))
    with open(HTML_PATH, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(out)


def main():
    files = scan_files()
    prev = load_csv()
    print(f"Quét {len(files)} file, CSV có {len(prev)} dòng")
    rows = build_rows(files, prev)
    write_csv(rows)
    write_md(rows)
    write_html(rows)
    print(f"Đã sinh bảng tra cứu: {len(rows)} tiện ích -> CSV, MD, HTML")


if __name__ == "__main__":
    sys.exit(main())
