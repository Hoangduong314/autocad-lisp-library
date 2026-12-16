# AutoCAD LISP Library

Bộ sưu tập tiện ích LISP cho AutoCAD: **105 file `.lsp` (mã nguồn AutoLISP)**, **9 `.vlx`**, **2 `.fas`**, cùng bảng tra cứu lệnh và thư mục `Favorite/` gồm 9 lisp dùng thường xuyên.

## Bảng tra cứu

| Tệp | Nội dung |
|---|---|
| [`TRA_CUU_LISP_AUTOCAD.html`](TRA_CUU_LISP_AUTOCAD.html) | Ứng dụng tra cứu trực quan: ô tìm kiếm + nút copy lệnh 1 click — [mở online](https://hoangduong314.github.io/autocad-lisp-library/TRA_CUU_LISP_AUTOCAD.html) |
| [`DANH_SACH_LISP_AUTOCAD.md`](DANH_SACH_LISP_AUTOCAD.md) | Danh sách đầy đủ theo nhóm chức năng (Block, Dimension & Leader, Text & Font, Hatch, Polyline, Layer, In ấn, Trắc địa…) |
| [`TRA_CUU_LISP_AUTOCAD.csv`](TRA_CUU_LISP_AUTOCAD.csv) | Cùng dữ liệu, mở bằng Excel |

## Cách dùng

1. Mở AutoCAD, gõ `APPLOAD` (hoặc kéo thả file `.lsp` / `.vlx` / `.fas` vào cửa sổ vẽ).
2. Thêm thư mục này vào **Trusted Locations** (Options → Files → Trusted Locations) để AutoCAD không hỏi lại mỗi lần nạp.
3. Muốn nạp tự động mỗi lần mở CAD: `APPLOAD` → **Startup Suite** → *Add*.
4. Chạy lệnh theo phím tắt ghi ở cột **Phím Tắt / Lệnh** trong bảng tra cứu (ví dụ `CBO`, `CBA`, `CRB`, `BFIND`…).

> `.vlx` / `.fas` là bản đã biên dịch, chỉ chạy trên phiên bản AutoCAD tương thích. Với `.lsp` nên nạp bản nguồn nếu muốn xem/sửa mã.

## Cập nhật bảng tra cứu

Bảng tra cứu được **tự sinh** từ nội dung thư viện bằng `tools/build_catalog.py`:

- Quét toàn bộ `*.lsp`, `*.scr`, `*.vlx`, `*.fas` (gốc + `Favorite/`).
- Đọc lệnh thật trong code (`(defun c:XXX)`), tự thêm file mới vào bảng.
- Lấy **mô tả + phân loại** từ `TRA_CUU_LISP_AUTOCAD.csv` (cột *Phân Loại*, *Tính Năng Chi Tiết* — sửa tay bằng Excel được).
- Ghi lại CSV + `DANH_SACH_LISP_AUTOCAD.md` + `TRA_CUU_LISP_AUTOCAD.html` (template ở `tools/template.html`).

Chạy tay: `python tools/build_catalog.py`

Tự động: workflow [`.github/workflows/build-catalog.yml`](.github/workflows/build-catalog.yml) chạy mỗi lần push thêm/sửa/xoá file lisp, rồi tự commit 3 file kết quả.

Quy tắc đặt tên file: `[Tiền tố]_[Tên mô tả][_Phiên bản].lsp`, file nên có `(defun c:LENH ...)` đúng lệnh muốn dùng.

## Cấu trúc

```
.
├── *.lsp, *.vlx, *.fas     # 116 tiện ích (đặt trực tiếp trong thư mục gốc)
├── Favorite/                # 9 lisp dùng thường xuyên (CBO, APO, CS_CreateSimilar…)
├── DANH_SACH_LISP_AUTOCAD.md
├── TRA_CUU_LISP_AUTOCAD.html
├── TRA_CUU_LISP_AUTOCAD.csv
├── tools/
│   ├── build_catalog.py     # sinh 3 file bảng tra cứu
│   └── template.html        # giao diện bảng tra cứu
└── .github/workflows/build-catalog.yml
```

## Ghi chú

- Bản quyền và tác giả của từng tiện ích được giữ nguyên trong phần header của file.
- Không đưa vào repo: file nén `IN HANG LOAT mpl2.rar` (chứa bộ cài + patch của phần mềm thương mại khác) và `ewqeqw.xps` (bản plot thừa).
- Đây là bản chính của bộ LISP: thư mục gốc trên Google Drive (`G:\My Drive\Libraries\Autocad\Lisp`) đã được xoá; repo này là bản chính thức. Các file đã bỏ khỏi bộ (bản trùng/cũ, file tổng hợp chồng lệnh) vẫn xem lại được trong lịch sử git.
