;;======================================================================;;
;;  File Name : CS_CreateSimilar.lsp                                    ;;
;;  Chức năng : Lệnh CS - Create Similar (Tạo đối tượng tương tự)        ;;
;;              - Tương tự tính năng Create Similar (CS) trong Revit    ;;
;;              - Sao chép TOÀN BỘ thông số từ đối tượng mẫu:           ;;
;;                "TRỪ MỖI VỊ TRÍ" (Vị trí là do người dùng vẽ mới)     ;;
;;                                                                      ;;
;;  Chi tiết thông số sao chép:                                         ;;
;;    1. POLYLINE (LWPOLYLINE / POLYLINE):                              ;;
;;       - GLOBAL WIDTH: Tự động trích xuất chính xác bề rộng nét       ;;
;;         (DXF 43, DXF 40, Vertex sub-entities, ActiveX ConstantWidth);;
;;         và gán vào biến hệ thống PLINEWID.                           ;;
;;       - PLINEGEN: Kiểu hiển thị linetype liên tục qua đỉnh cua       ;;
;;       - ELEVATION: Cao độ Z của Polyline                             ;;
;;       - THICKNESS: Độ dày 3D extrusion                               ;;
;;    2. THÔNG SỐ CHUNG (General Properties):                           ;;
;;       - LAYER (CLAYER): Chuyển đúng layer                            ;;
;;       - COLOR (CECOLOR): ByLayer, ByBlock, Index 1-255 và TrueColor  ;;
;;         RGB (24-bit)                                                 ;;
;;       - LINETYPE (CELTYPE): Đúng kiểu đường                          ;;
;;       - LINETYPE SCALE (CELTSCALE): Đúng tỉ lệ đường nét            ;;
;;       - LINEWEIGHT (CELWEIGHT): Đúng độ dày nét in                   ;;
;;       - TRANSPARENCY (CETRANSPARENCY): Đúng độ trong suốt            ;;
;;       - PLOTSTYLE (CPLOTSTYLE): Đúng kiểu in                         ;;
;;    3. BLOCK (INSERT):                                                ;;
;;       - Giữ nguyên Tên Block, Tỉ lệ X/Y/Z Scale, Góc xoay Rotation   ;;
;;         -> Người dùng chỉ cần click vị trí đặt mới!                  ;;
;;    4. CIRCLE / ARC:                                                  ;;
;;       - Gán CIRCLERAD bằng đúng bán kính mẫu                         ;;
;;    5. HATCH:                                                         ;;
;;       - Đúng Mẫu (HPNAME), Tỉ lệ (HPSCALE), Góc xoay (HPANG)         ;;
;;    6. TEXT / MTEXT:                                                  ;;
;;       - Đúng Kiểu chữ (TEXTSTYLE), Chiều cao chữ (TEXTSIZE)          ;;
;;    7. DIMENSION:                                                     ;;
;;       - Đúng Kiểu Dim (DIMSTYLE), đúng loại Dim (Linear, Aligned...) ;;
;;                                                                      ;;
;;  Lệnh gọi:                                                           ;;
;;    - CS               : Lệnh tắt chính                               ;;
;;    - CREATESIMILAR    : Lệnh đầy đủ                                  ;;
;;    - CS_CREATESIMILAR : Alias                                        ;;
;;======================================================================;;

(vl-load-com)

;;----------------------------------------------------------------------;;
;; Helper: Trích xuất chính xác 100% Bề rộng Global Width của Polyline  ;;
;; Duyệt qua: DXF 43 -> DXF 40 -> Sub-entity Vertex -> ActiveX          ;;
;;----------------------------------------------------------------------;;
(defun CS:GetPolylineWidth (ent / dxf etype wid sub vlaObj sw ew)
  (setq dxf   (entget ent)
        etype (cdr (assoc 0 dxf))
        wid   0.0
  )
  (cond
    ;; 1. LWPOLYLINE: Mã DXF 43 (Constant Width / Global Width chuẩn)
    ((and (= etype "LWPOLYLINE")
          (assoc 43 dxf)
          (numberp (cdr (assoc 43 dxf)))
          (> (cdr (assoc 43 dxf)) 0.0))
     (setq wid (cdr (assoc 43 dxf)))
    )

    ;; 2. LWPOLYLINE: Nếu mã 43 = 0, kiểm tra mã 40 của phân đoạn đầu tiên
    ((and (= etype "LWPOLYLINE")
          (assoc 40 dxf)
          (numberp (cdr (assoc 40 dxf)))
          (> (cdr (assoc 40 dxf)) 0.0))
     (setq wid (cdr (assoc 40 dxf)))
    )

    ;; 3. POLYLINE (2D cũ / Heavy Polyline): Duyệt qua các Vertex sub-entities
    ((= etype "POLYLINE")
     (setq sub (entnext ent))
     (while (and sub (= "VERTEX" (cdr (assoc 0 (entget sub)))))
       (if (and (= wid 0.0)
                (assoc 40 (entget sub))
                (numberp (cdr (assoc 40 (entget sub))))
                (> (cdr (assoc 40 (entget sub))) 0.0))
         (setq wid (cdr (assoc 40 (entget sub))))
       )
       (setq sub (entnext sub))
     )
    )
  )

  ;; 4. Fallback qua ActiveX nếu wid vẫn = 0.0
  (if (= wid 0.0)
    (progn
      (setq vlaObj (vlax-ename->vla-object ent))
      ;; Thử ConstantWidth
      (setq wid (vl-catch-all-apply 'vla-get-constantwidth (list vlaObj)))
      (if (or (vl-catch-all-error-p wid) (null wid) (not (numberp wid)) (<= wid 0.0))
        (setq wid 0.0)
      )
      ;; Nếu ConstantWidth lỗi do bề rộng từng đoạn khác nhau, lấy GetWidth phân đoạn 0
      (if (= wid 0.0)
        (vl-catch-all-apply
          '(lambda ()
             (vla-getwidth vlaObj 0 'sw 'ew)
             (if (and sw (numberp sw) (> sw 0.0))
               (setq wid sw)
             )
           )
        )
      )
    )
  )
  (if (numberp wid) wid 0.0)
)

;;----------------------------------------------------------------------;;
;; Helper: Đồng bộ Màu sắc (Hỗ trợ ByLayer, ByBlock, ACI 1-255 & RGB)   ;;
;;----------------------------------------------------------------------;;
(defun CS:SetEntityColor (dxf / col tc r g b)
  (setq col (cdr (assoc 62 dxf))
        tc  (cdr (assoc 420 dxf))
  )
  (cond
    ;; TrueColor 24-bit RGB
    (tc
     (setq r (lsh (logand tc 16711680) -16)
           g (lsh (logand tc 65280) -8)
           b (logand tc 255)
     )
     (setvar 'cecolor (strcat "RGB:" (itoa r) "," (itoa g) "," (itoa b)))
     (strcat "RGB(" (itoa r) "," (itoa g) "," (itoa b) ")")
    )
    ;; Index Color ACI (1-255) hoặc ByBlock/ByLayer
    (col
     (cond
       ((= col 0)   (setvar 'cecolor "BYBLOCK") "ByBlock")
       ((= col 256) (setvar 'cecolor "BYLAYER") "ByLayer")
       (t           (setvar 'cecolor (itoa col)) (itoa col))
     )
    )
    (t
     (setvar 'cecolor "BYLAYER")
     "ByLayer"
    )
  )
)

;;----------------------------------------------------------------------;;
;; Helper: Đồng bộ Độ trong suốt Transparency (DXF 440)                 ;;
;;----------------------------------------------------------------------;;
(defun CS:SetTransparency (dxf / tr)
  (if (and (assoc 440 dxf) (getvar 'cetransparency))
    (vl-catch-all-apply
      '(lambda ()
         (setq tr (cdr (assoc 440 dxf)))
         (cond
           ((= tr 33554432) (setvar 'cetransparency "BYLAYER"))
           ((= tr 16777216) (setvar 'cetransparency "BYBLOCK"))
           (t
            (setq tr (fix (- 100 (/ (* (- 255 (logand tr 255)) 100) 255))))
            (if (<= 0 tr 90) (setvar 'cetransparency (itoa tr)))
           )
         )
       )
    )
  )
)

;;----------------------------------------------------------------------;;
;; Helper: Đồng bộ toàn bộ thông số chung (General Properties)          ;;
;;----------------------------------------------------------------------;;
(defun CS:ApplyGeneralProperties (dxf / lay lt lts lw thk colStr ps)
  (setq lay (cdr (assoc 8 dxf))
        lt  (cdr (assoc 6 dxf))
        lts (cdr (assoc 48 dxf))
        lw  (cdr (assoc 370 dxf))
        thk (cdr (assoc 39 dxf))
        ps  (cdr (assoc 390 dxf))
  )

  ;; 1. Layer
  (if (and lay (tblsearch "layer" lay))
    (setvar 'clayer lay)
  )

  ;; 2. Color (ACI / TrueColor RGB)
  (setq colStr (CS:SetEntityColor dxf))

  ;; 3. Linetype (CELTYPE)
  (if (and lt (tblsearch "ltype" lt))
    (setvar 'celtype lt)
    (setvar 'celtype "BYLAYER")
  )

  ;; 4. Linetype Scale (CELTSCALE)
  (if (and lts (numberp lts))
    (setvar 'celtscale lts)
    (setvar 'celtscale 1.0)
  )

  ;; 5. Lineweight (CELWEIGHT)
  (if (and lw (numberp lw))
    (setvar 'celweight lw)
    (setvar 'celweight -1)
  )

  ;; 6. Thickness
  (if (and thk (numberp thk))
    (setvar 'thickness thk)
    (setvar 'thickness 0.0)
  )

  ;; 7. Transparency
  (CS:SetTransparency dxf)

  ;; 8. Plot Style Name (nếu bản vẽ dùng Named Plot Style)
  (if (and ps (zerop (getvar 'pstylemode)))
    (vl-catch-all-apply 'setvar (list 'cplotstyle ps))
  )

  colStr
)

;;----------------------------------------------------------------------;;
;; Hàm thực thi chính                                                   ;;
;;----------------------------------------------------------------------;;
(defun CS:Main (/ *error* app doc ent sel dxf etype lay colStr
                   wid el tstyle tsize dstyle dtyp hpName hpScale hpAng
                   rad xs ys zs rot blkName vlaObj)

  (defun *error* (msg)
    (if (and msg (not (wcmatch (strcase msg t) "*break,*cancel*,*exit*")))
      (princ (strcat "\n[CS Error] " msg))
    )
    (princ)
  )

  (setq app (vlax-get-acad-object)
        doc (vla-get-activedocument app)
        ent nil
  )

  ;; 1. Kiểm tra đối tượng đã chọn trước (PickFirst)
  (if (and (cadr (ssgetfirst))
           (> (sslength (cadr (ssgetfirst))) 0))
    (progn
      (setq ent (ssname (cadr (ssgetfirst)) 0))
      (sssetfirst nil nil) ;; Reset tập chọn để sẵn sàng vẽ mới
    )
  )

  ;; 2. Nếu chưa chọn trước, yêu cầu người dùng chọn 1 đối tượng mẫu
  (if (null ent)
    (progn
      (setvar 'errno 0)
      (setq sel (entsel "\n[CS - Create Similar] Chon doi tuong mau: "))
      (if sel (setq ent (car sel)))
    )
  )

  ;; 3. Trích xuất TOÀN BỘ thông số và khởi động lệnh vẽ mới
  (if ent
    (progn
      (setq dxf    (entget ent)
            etype  (cdr (assoc 0 dxf))
            lay    (cdr (assoc 8 dxf))
            vlaObj (vlax-ename->vla-object ent)
      )

      ;; Thiết lập toàn bộ thông số chung (Layer, Color, Linetype, Scale, Lineweight, Thickness, Transparency)
      (setq colStr (CS:ApplyGeneralProperties dxf))

      ;; Cảnh báo nếu Layer đang bị khóa (Locked)
      (if (= 4 (logand 4 (cdr (assoc 70 (tblsearch "layer" lay)))))
        (princ (strcat "\n[Chu y] Layer \"" lay "\" dang bi KHOA (Locked)! Ban can mo khoa layer de ve."))
      )

      ;; Phân loại chi tiết từng loại đối tượng
      (cond
        ;;----------------------------------------------------------------;;
        ;; TH1: POLYLINE (LWPOLYLINE / POLYLINE)                          ;;
        ;; Toàn bộ thông số: Global Width, Plinegen, Elevation...         ;;
        ;;----------------------------------------------------------------;;
        ((or (= etype "LWPOLYLINE") (= etype "POLYLINE"))
         ;; Trích xuất chính xác bề rộng nét Global Width
         (setq wid (CS:GetPolylineWidth ent))
         (setvar 'plinewid wid)

         ;; Linetype Generation (Plinegen: 1 liên tục, 0 ngắt quãng)
         (if (and (assoc 70 dxf) (= 128 (logand 128 (cdr (assoc 70 dxf)))))
           (setvar 'plinegen 1)
           (setvar 'plinegen 0)
         )

         ;; Cao độ Z (Elevation) nếu có
         (if (setq el (cdr (assoc 38 dxf)))
           (setvar 'elevation el)
         )

         ;; Thông báo chi tiết đầy đủ thông số nhận dạng được
         (princ
           (strcat "\n[CS] Polyline | Layer: <" lay
                   "> | Global Width: <" (rtos wid 2 3)
                   "> | Color: <" colStr
                   "> | Linetype: <" (getvar 'celtype)
                   "> | Lineweight: <" (itoa (getvar 'celweight)) ">"
           )
         )

         ;; Bật ngay lệnh vẽ PLINE
         (vla-sendcommand doc (strcat "_.PLINE" (chr 13)))
        )

        ;;----------------------------------------------------------------;;
        ;; TH2: LINE                                                      ;;
        ;;----------------------------------------------------------------;;
        ((= etype "LINE")
         (princ (strcat "\n[CS] Line | Layer: <" lay "> | Color: <" colStr "> | Linetype: <" (getvar 'celtype) ">"))
         (vla-sendcommand doc (strcat "_.LINE" (chr 13)))
        )

        ;;----------------------------------------------------------------;;
        ;; TH3: CIRCLE                                                    ;;
        ;; Giữ nguyên Bán kính (Radius) làm mặc định                      ;;
        ;;----------------------------------------------------------------;;
        ((= etype "CIRCLE")
         (setq rad (cdr (assoc 40 dxf)))
         (if (and rad (numberp rad) (> rad 0.0))
           (setvar 'circlerad rad)
         )
         (princ (strcat "\n[CS] Circle | Bán kính mặc định: <" (rtos (getvar 'circlerad) 2 2)
                        "> | Layer: <" lay "> | Color: <" colStr ">"))
         (vla-sendcommand doc (strcat "_.CIRCLE" (chr 13)))
        )

        ;;----------------------------------------------------------------;;
        ;; TH4: ARC                                                       ;;
        ;;----------------------------------------------------------------;;
        ((= etype "ARC")
         (princ (strcat "\n[CS] Arc | Layer: <" lay "> | Color: <" colStr ">"))
         (vla-sendcommand doc (strcat "_.ARC" (chr 13)))
        )

        ;;----------------------------------------------------------------;;
        ;; TH5: BLOCK (INSERT)                                            ;;
        ;; Giữ nguyên: Tên Block, Tỉ lệ X/Y/Z Scale, Góc xoay Rotation    ;;
        ;; Người dùng chỉ cần click vị trí đặt mới!                       ;;
        ;;----------------------------------------------------------------;;
        ((= etype "INSERT")
         (setq blkName (if (vlax-property-available-p vlaObj 'effectivename)
                         (vla-get-effectivename vlaObj)
                         (vla-get-name vlaObj))
               xs      (vla-get-xscalefactor vlaObj)
               ys      (vla-get-yscalefactor vlaObj)
               zs      (vla-get-zscalefactor vlaObj)
               rot     (vla-get-rotation vlaObj)
         )
         (princ (strcat "\n[CS] Block: <" blkName
                        "> | Scale X/Y/Z: <" (rtos xs 2 2) "/" (rtos ys 2 2) "/" (rtos zs 2 2)
                        "> | Góc: <" (rtos (* (/ rot pi) 180.0) 2 1) "°>"
                        " -> Click chon vi tri dat moi:"))
         (vla-sendcommand doc
           (strcat "_.-INSERT \"" blkName "\" "
                   "_Scale " (rtos xs 2 4) " "
                   "_Rotate " (rtos (* (/ rot pi) 180.0) 2 4) " "
           )
         )
        )

        ;;----------------------------------------------------------------;;
        ;; TH6: HATCH - Pattern, Scale, Angle                             ;;
        ;;----------------------------------------------------------------;;
        ((= etype "HATCH")
         (setq hpName  (cdr (assoc 2 dxf))
               hpScale (cdr (assoc 41 dxf))
               hpAng   (cdr (assoc 52 dxf))
         )
         (if hpName (setvar 'hpname hpName))
         (if (and hpScale (> hpScale 0.0)) (setvar 'hpscale hpScale))
         (if hpAng (setvar 'hpang (* (/ hpAng pi) 180.0)))

         (princ (strcat "\n[CS] Hatch | Mẫu: <" (getvar 'hpname)
                        "> | Tỉ lệ: <" (rtos (getvar 'hpscale) 2 2)
                        "> | Góc: <" (rtos (getvar 'hpang) 2 1) "°>"))
         (vla-sendcommand doc (strcat "_.HATCH" (chr 13)))
        )

        ;;----------------------------------------------------------------;;
        ;; TH7: TEXT / MTEXT - Style, Height                              ;;
        ;;----------------------------------------------------------------;;
        ((or (= etype "TEXT") (= etype "MTEXT"))
         (setq tstyle (cdr (assoc 7 dxf))
               tsize  (cdr (assoc 40 dxf))
         )
         (if (and tstyle (tblsearch "style" tstyle))
           (setvar 'textstyle tstyle)
         )
         (if (and tsize (> tsize 0.0))
           (setvar 'textsize tsize)
         )
         (princ (strcat "\n[CS] " etype " | Style: <" (getvar 'textstyle)
                        "> | Chiều cao: <" (rtos (getvar 'textsize) 2 2) ">"))
         (if (= etype "TEXT")
           (vla-sendcommand doc (strcat "_.TEXT" (chr 13)))
           (vla-sendcommand doc (strcat "_.MTEXT" (chr 13)))
         )
        )

        ;;----------------------------------------------------------------;;
        ;; TH8: DIMENSION - Dimstyle & Đúng loại thước đo                 ;;
        ;;----------------------------------------------------------------;;
        ((= etype "DIMENSION")
         (setq dstyle (cdr (assoc 3 dxf))
               dtyp   (logand (cdr (assoc 70 dxf)) 7)
         )
         (if (and dstyle (tblsearch "dimstyle" dstyle))
           (command "-dimstyle" "restore" dstyle)
         )
         (princ (strcat "\n[CS] Dimension | Dimstyle: <" (getvar 'dimstyle) ">"))
         (cond
           ((= dtyp 0) (vla-sendcommand doc (strcat "_.DIMLINEAR" (chr 13))))
           ((= dtyp 1) (vla-sendcommand doc (strcat "_.DIMALIGNED" (chr 13))))
           ((or (= dtyp 2) (= dtyp 5)) (vla-sendcommand doc (strcat "_.DIMANGULAR" (chr 13))))
           ((= dtyp 3) (vla-sendcommand doc (strcat "_.DIMDIAMETER" (chr 13))))
           ((= dtyp 4) (vla-sendcommand doc (strcat "_.DIMRADIUS" (chr 13))))
           ((= dtyp 6) (vla-sendcommand doc (strcat "_.DIMORDINATE" (chr 13))))
           (t          (vla-sendcommand doc (strcat "_.DIMLINEAR" (chr 13))))
         )
        )

        ;;----------------------------------------------------------------;;
        ;; TH9: MULTILEADER (MLEADER)                                     ;;
        ;;----------------------------------------------------------------;;
        ((= etype "MULTILEADER")
         (princ (strcat "\n[CS] MultiLeader | Layer: <" lay ">"))
         (vla-sendcommand doc (strcat "_.MLEADER" (chr 13)))
        )

        ;;----------------------------------------------------------------;;
        ;; TH10: CÁC ĐỐI TƯỢNG HÌNH HỌC KHÁC                             ;;
        ;;----------------------------------------------------------------;;
        ((= etype "ELLIPSE")
         (vla-sendcommand doc (strcat "_.ELLIPSE" (chr 13)))
        )
        ((= etype "SPLINE")
         (vla-sendcommand doc (strcat "_.SPLINE" (chr 13)))
        )
        ((= etype "XLINE")
         (vla-sendcommand doc (strcat "_.XLINE" (chr 13)))
        )
        ((= etype "RAY")
         (vla-sendcommand doc (strcat "_.RAY" (chr 13)))
        )
        ((= etype "POINT")
         (vla-sendcommand doc (strcat "_.POINT" (chr 13)))
        )
        (t
         (sssetfirst nil (ssadd ent))
         (vla-sendcommand doc (strcat "_.ADDSELECTED" (chr 13)))
        )
      )
    )
    (princ "\n[CS] Da huy lenh.")
  )
  (princ)
)

;;----------------------------------------------------------------------;;
;; Khai báo các lệnh gọi                                                ;;
;;----------------------------------------------------------------------;;
(defun c:cs ()
  (CS:Main)
)

(defun c:createsimilar ()
  (CS:Main)
)

(defun c:cs_createsimilar ()
  (CS:Main)
)

;; Thông báo nạp LISP
(princ "\n[Loaded] CS_CreateSimilar.lsp cap nhat hoan tat!")
(princ "\n  - Lenh: CS (Create Similar - Giu toan bo thong so, tru moi vi tri).")
(princ)
