# AutoCAD LISP Library

Bộ sưu tập tiện ích LISP cho AutoCAD: **112 file `.lsp` (mã nguồn AutoLISP)**, **10 `.vlx`**, **2 `.fas`**, cùng bảng tra cứu lệnh và thư mục `Favorite/` gồm 9 lisp dùng thường xuyên.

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

## Cấu trúc

```
.
├── *.lsp, *.vlx, *.fas     # 124 tiện ích (đặt trực tiếp trong thư mục gốc)
├── Favorite/               # 9 lisp dùng thường xuyên (CBO, APO, CS_CreateSimilar…)
├── edate.scr               # script AutoCAD
├── DANH_SACH_LISP_AUTOCAD.md
├── TRA_CUU_LISP_AUTOCAD.html
└── TRA_CUU_LISP_AUTOCAD.csv
```

## Ghi chú

- Bản quyền và tác giả của từng tiện ích được giữ nguyên trong phần header của file.
- Không đưa vào repo: file nén `IN HANG LOAT mpl2.rar` (chứa bộ cài + patch của phần mềm thương mại khác) và `ewqeqw.xps` (bản plot thừa).
- File gốc được lưu tại `G:\My Drive\Libraries\Autocad\Lisp`; các liên kết trong `DANH_SACH_LISP_AUTOCAD.md` đã được đổi sang đường dẫn tương đối để mở được trực tiếp trên GitHub.
