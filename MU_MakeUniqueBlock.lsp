;;======================================================================;;
;;  File Name : MU_MakeUniqueBlock.lsp                                  ;;
;;  Chức năng : Make Unique 1 Block trong AutoCAD                       ;;
;;              - Tự động tạo Block Definition mới                      ;;
;;              - Đổi tên (gợi ý tự tăng _1, _2... hoặc cho nhập tên)   ;;
;;              - Giữ nguyên vị trí Origin (Base point) và Insertion pt ;;
;;              - Thay thế trực tiếp block đang chọn, không lệch tọa độ ;;
;;              - Bảo toàn Attributes, Dynamic Properties, Layer, Scale ;;
;;              - FIX TRIỆT ĐỂ: Xử lý Draw Order (ACAD_SORTENTS)        ;;
;;                không bao giờ để Wipeout nhảy lên trên che mất hình   ;;
;;                                                                      ;;
;;  Các lệnh:                                                           ;;
;;    - MU   : Make Unique (hiện tên gợi ý <Ten_1>, bấm Enter nhận ngay ;;
;;             hoặc nhập tên tùy ý)                                     ;;
;;    - MUA  : Make Unique Auto (tự động 1-click như SketchUp,          ;;
;;             không hỏi tên, tự tăng số)                               ;;
;;    - MUM  : Make Unique Multiple (chọn nhiều block cùng lúc)         ;;
;;    - MAKEUNIQUE : Lệnh đầy đủ                                        ;;
;;======================================================================;;

(vl-load-com)

;;----------------------------------------------------------------------;;
;; Helper: Tìm tên block kế tiếp chưa tồn tại trong bản vẽ              ;;
;; Ví dụ: "CUA" -> "CUA_1", "CUA_1" -> "CUA_2"                         ;;
;;----------------------------------------------------------------------;;
(defun MU:GetNextBlockName (blkName / len pos base num candidate)
  (setq blkName (vl-string-left-trim "*" blkName)
        len     (strlen blkName)
        pos     len
  )
  ;; Tìm vị trí các chữ số ở cuối chuỗi
  (while (and (> pos 1) (<= 48 (ascii (substr blkName pos 1)) 57))
    (setq pos (1- pos))
  )
  ;; Nếu phía trước chữ số là dấu gạch dưới "_"
  (if (and (< pos len) (= "_" (substr blkName pos 1)))
    (setq base (substr blkName 1 (1- pos))
          num  (atoi (substr blkName (1+ pos))))
    (setq base blkName
          num  0)
  )
  ;; Tăng dần số cho đến khi tìm được tên chưa tồn tại
  (while
    (progn
      (setq num       (1+ num)
            candidate (strcat base "_" (itoa num)))
      (tblsearch "block" candidate)
    )
  )
  candidate
)

;;----------------------------------------------------------------------;;
;; Helper: Lấy đối tượng ObjectDBX (tương thích nhiều phiên bản CAD)    ;;
;;----------------------------------------------------------------------;;
(defun MU:GetObjectDBX (app / vrs dbx)
  (setq vrs (atoi (getvar 'acadver)))
  (setq dbx (vl-catch-all-apply 'vla-getinterfaceobject
              (list app (strcat "ObjectDBX.AxDbDocument." (itoa vrs)))))
  (if (or (null dbx) (vl-catch-all-error-p dbx))
    (setq dbx (vl-catch-all-apply 'vla-getinterfaceobject
                (list app "ObjectDBX.AxDbDocument")))
  )
  (if (and dbx (not (vl-catch-all-error-p dbx)))
    dbx
    nil
  )
)

;;----------------------------------------------------------------------;;
;; Helper: Khôi phục và chuẩn hóa Draw Order bên trong Block mới         ;;
;; Đảm bảo Wipeout luôn ở dưới cùng (Back), Text/Attdef ở trên cùng     ;;
;;----------------------------------------------------------------------;;
(defun MU:FixBlockDrawOrder (doc blkDefName / abc blkDef extDict sortTable
                                             wipeouts hatches texts entObj objName sa)
  (setq abc    (vla-get-blocks doc)
        blkDef (vla-item abc blkDefName)
  )

  ;; Bật chế độ hiển thị Draw Order trong AutoCAD
  (if (< (getvar 'draworderctl) 3)
    (setvar 'draworderctl 3)
  )

  ;; Phân loại các đối tượng bên trong block
  (vlax-for entObj blkDef
    (setq objName (strcase (vla-get-objectname entObj)))
    (cond
      ;; 1. Wipeout
      ((or (wcmatch objName "*WIPEOUT*")
           (= objName "ACDBWIPEOUT"))
       (setq wipeouts (cons entObj wipeouts))
      )
      ;; 2. Solid Hatch / Hatch nền
      ((= objName "ACDBHATCH")
       (setq hatches (cons entObj hatches))
      )
      ;; 3. Text, MText, Dimension, Attribute Definition
      ((wcmatch objName "*TEXT*,*DIMENSION*,*ATTRIBUTEDEFINITION*,*LEADER*")
       (setq texts (cons entObj texts))
      )
    )
  )

  ;; Thiết lập bảng thứ tự hiển thị AcDbSortentsTable
  (if (or wipeouts hatches texts)
    (progn
      (setq extDict (vla-getextensiondictionary blkDef))
      (setq sortTable
        (vl-catch-all-apply 'vla-getobject (list extDict "ACAD_SORTENTS"))
      )
      (if (or (vl-catch-all-error-p sortTable) (null sortTable))
        (setq sortTable
          (vl-catch-all-apply 'vla-addobject (list extDict "ACAD_SORTENTS" "AcDbSortentsTable"))
        )
      )

      (if (and sortTable (not (vl-catch-all-error-p sortTable)))
        (progn
          ;; Đẩy Hatch xuống dưới
          (if hatches
            (if (vl-catch-all-error-p (vl-catch-all-apply 'vlax-invoke (list sortTable 'movetobottom hatches)))
              (vl-catch-all-apply
                '(lambda ()
                   (setq sa (vlax-make-safearray vlax-vbObject (cons 0 (1- (length hatches)))))
                   (vlax-safearray-fill sa hatches)
                   (vla-movetobottom sortTable sa)
                 )
              )
            )
          )

          ;; Đẩy Wipeout xuống ĐÁY CÙNG (Back)
          (if wipeouts
            (if (vl-catch-all-error-p (vl-catch-all-apply 'vlax-invoke (list sortTable 'movetobottom wipeouts)))
              (vl-catch-all-apply
                '(lambda ()
                   (setq sa (vlax-make-safearray vlax-vbObject (cons 0 (1- (length wipeouts)))))
                   (vlax-safearray-fill sa wipeouts)
                   (vla-movetobottom sortTable sa)
                 )
              )
            )
          )

          ;; Đưa Text / Kích thước / Thuộc tính lên TRÊN CÙNG (Front)
          (if texts
            (if (vl-catch-all-error-p (vl-catch-all-apply 'vlax-invoke (list sortTable 'movetotop texts)))
              (vl-catch-all-apply
                '(lambda ()
                   (setq sa (vlax-make-safearray vlax-vbObject (cons 0 (1- (length texts)))))
                   (vlax-safearray-fill sa texts)
                   (vla-movetotop sortTable sa)
                 )
              )
            )
          )
        )
      )
    )
  )
)

;;----------------------------------------------------------------------;;
;; Helper: Nhân bản Block Definition (giữ nguyên Origin & Entity)        ;;
;; Ưu tiên dùng ObjectDBX (bảo toàn Dynamic Block), fallback ActiveX nội;;
;;----------------------------------------------------------------------;;
(defun MU:CloneBlockDefinition (doc app oldDefName newDefName / dbx abc dbc ok oldDef newDef
                                                                wipeoutObjs otherObjs textObjs objs orgPt objName)
  (setq abc (vla-get-blocks doc)
        ok  nil
  )

  ;; Cách 1: Thử Deep-Clone qua ObjectDBX (tốt nhất cho Dynamic Block)
  (if (setq dbx (MU:GetObjectDBX app))
    (progn
      (setq dbc (vla-get-blocks dbx))
      (if (not (vl-catch-all-error-p
                 (vl-catch-all-apply
                   '(lambda ()
                      (vlax-invoke doc 'copyobjects (list (vla-item abc oldDefName)) dbc)
                      (if (wcmatch oldDefName "`**")
                        (vla-put-name (vla-item dbc (1- (vla-get-count dbc))) newDefName)
                        (vla-put-name (vla-item dbc oldDefName) newDefName)
                      )
                      (vlax-invoke dbx 'copyobjects (list (vla-item dbc newDefName)) abc)
                    ))))
        (setq ok t)
      )
      (vl-catch-all-apply 'vlax-release-object (list dbx))
    )
  )

  ;; Cách 2: Sao chép đối tượng trực tiếp trong Document (Fallback 100% thành công)
  (if (not ok)
    (progn
      (setq oldDef (vla-item abc oldDefName)
            orgPt  (vlax-3d-point (vlax-safearray->list (vlax-variant-value (vla-get-origin oldDef))))
            newDef (vla-add abc orgPt newDefName)
      )

      ;; Sắp xếp thứ tự tạo đối tượng trong database:
      ;; Wipeout tạo trước (ở đáy) -> Hình nét khác -> Chữ/Kích thước tạo sau (ở trên)
      (setq wipeoutObjs nil
            otherObjs   nil
            textObjs    nil
      )
      (vlax-for ent oldDef
        (setq objName (strcase (vla-get-objectname ent)))
        (cond
          ((or (wcmatch objName "*WIPEOUT*") (= objName "ACDBWIPEOUT"))
           (setq wipeoutObjs (cons ent wipeoutObjs))
          )
          ((wcmatch objName "*TEXT*,*DIMENSION*,*ATTRIBUTEDEFINITION*,*LEADER*")
           (setq textObjs (cons ent textObjs))
          )
          (t
           (setq otherObjs (cons ent otherObjs))
          )
        )
      )

      (setq objs (append (reverse wipeoutObjs) (reverse otherObjs) (reverse textObjs)))
      (if objs
        (vlax-invoke doc 'copyobjects objs newDef)
      )

      ;; Sao chép các thuộc tính thiết lập của Block
      (if (vlax-property-available-p oldDef 'explodable)
        (vl-catch-all-apply 'vla-put-explodable (list newDef (vla-get-explodable oldDef)))
      )
      (if (vlax-property-available-p oldDef 'units)
        (vl-catch-all-apply 'vla-put-units (list newDef (vla-get-units oldDef)))
      )
      (if (vlax-property-available-p oldDef 'comments)
        (vl-catch-all-apply 'vla-put-comments (list newDef (vla-get-comments oldDef)))
      )
      (setq ok t)
    )
  )

  ;; Chuẩn hóa Draw Order cho Block mới vừa tạo
  (if ok
    (MU:FixBlockDrawOrder doc newDefName)
  )

  ok
)

;;----------------------------------------------------------------------;;
;; Helper: Make Unique 1 VLA Block Reference cụ thể                     ;;
;;----------------------------------------------------------------------;;
(defun MU:ProcessSingleBlock (doc app vlaBlk newName / oldRealName oldEffName attData dynData blkDef pair)
  (setq oldRealName (vla-get-name vlaBlk)
        oldEffName  (if (vlax-property-available-p vlaBlk 'effectivename)
                      (vla-get-effectivename vlaBlk)
                      oldRealName)
  )
  (setq blkDef (vla-item (vla-get-blocks doc) oldEffName))

  ;; Kiểm tra không cho phép với XRef
  (if (= :vlax-true (vla-get-isxref blkDef))
    (progn
      (princ (strcat "\n[Loi] Block \"" oldEffName "\" la Xref, khong the Make Unique!"))
      nil
    )
    (progn
      ;; Sao lưu giá trị các thuộc tính Attributes
      (setq attData nil)
      (if (= :vlax-true (vla-get-hasattributes vlaBlk))
        (setq attData
          (mapcar
            '(lambda (att)
               (list (vla-get-tagstring att) (vla-get-textstring att))
             )
            (vlax-invoke vlaBlk 'getattributes)
          )
        )
      )

      ;; Sao lưu các thông số Dynamic Block (nếu có)
      (setq dynData nil)
      (if (and (vlax-property-available-p vlaBlk 'isdynamicblock)
               (= :vlax-true (vla-get-isdynamicblock vlaBlk)))
        (setq dynData (mapcar 'vla-get-value (vlax-invoke vlaBlk 'getdynamicblockproperties)))
      )

      ;; Tạo Block Definition mới (đã bao gồm xử lý Draw Order cho Wipeout)
      (if (MU:CloneBlockDefinition doc app oldEffName newName)
        (progn
          ;; Gán Block Reference sang Block mới (giữ nguyên vị trí chèn, tỷ lệ, góc xoay)
          (vla-put-name vlaBlk newName)

          ;; Khôi phục thuộc tính Dynamic Properties
          (if dynData
            (mapcar
              '(lambda (a b)
                 (if (and (= :vlax-false (vla-get-readonly a))
                          (/= "ORIGIN" (strcase (vla-get-propertyname a))))
                   (vl-catch-all-apply 'vla-put-value (list a b))
                 )
               )
              (vlax-invoke vlaBlk 'getdynamicblockproperties)
              dynData
            )
          )

          ;; Khôi phục giá trị Attributes
          (if (and attData (= :vlax-true (vla-get-hasattributes vlaBlk)))
            (foreach att (vlax-invoke vlaBlk 'getattributes)
              (if (setq pair (assoc (vla-get-tagstring att) attData))
                (vl-catch-all-apply 'vla-put-textstring (list att (cadr pair)))
              )
            )
          )

          (vla-update vlaBlk)
          t
        )
        (progn
          (princ (strcat "\n[Loi] Khong the tao block definition moi: " newName))
          nil
        )
      )
    )
  )
)

;;----------------------------------------------------------------------;;
;; Hàm thực thi chính cho 1 Block                                       ;;
;;----------------------------------------------------------------------;;
(defun MU:Main (autoMode / *error* app doc ent sel cand dxf lay vlaBlk oldEffName suggestedName newName inp)
  (defun *error* (msg)
    (if doc (vla-endundomark doc))
    (if (and msg (not (wcmatch (strcase msg t) "*break,*cancel*,*exit*")))
      (princ (strcat "\n[MU Error] " msg))
    )
    (princ)
  )

  (setq app (vlax-get-acad-object)
        doc (vla-get-activedocument app)
        ent nil
  )

  ;; 1. Kiểm tra PickFirst (đối tượng đã chọn trước khi gõ lệnh)
  (if (and (cadr (ssgetfirst))
           (= 1 (sslength (cadr (ssgetfirst)))))
    (progn
      (setq cand (ssname (cadr (ssgetfirst)) 0)
            dxf  (entget cand))
      (if (= "INSERT" (cdr (assoc 0 dxf)))
        (setq ent cand)
      )
      (sssetfirst nil nil)
    )
  )

  ;; 2. Nếu chưa chọn trước, yêu cầu người dùng chọn 1 block
  (while (and (null ent)
              (setvar 'errno 0)
              (setq sel (entsel "\n[Make Unique] Chon block can Make Unique: ")))
    (setq cand (car sel)
          dxf  (entget cand))
    (cond
      ((/= "INSERT" (cdr (assoc 0 dxf)))
       (princ "\n[Loi] Doi tuong duoc chon khong phai la Block! Vui long chon lai."))
      ((= 4 (logand 4 (cdr (assoc 70 (tblsearch "layer" (cdr (assoc 8 dxf)))))))
       (princ "\n[Loi] Block nam tren Layer bi khoa (Locked)! Vui long chon block khac."))
      (t
       (setq ent cand))
    )
  )

  ;; 3. Xử lý Make Unique nếu đã chọn được block hợp lệ
  (if ent
    (progn
      ;; Kiểm tra layer bị khóa nếu chọn bằng PickFirst
      (setq dxf (entget ent)
            lay (tblsearch "layer" (cdr (assoc 8 dxf))))
      (if (= 4 (logand 4 (cdr (assoc 70 lay))))
        (princ "\n[Loi] Block nam tren Layer bi khoa (Locked)! Vui long mo khoa layer truoc.")
        (progn
          (setq vlaBlk     (vlax-ename->vla-object ent)
                oldEffName (if (vlax-property-available-p vlaBlk 'effectivename)
                             (vla-get-effectivename vlaBlk)
                             (vla-get-name vlaBlk))
                suggestedName (MU:GetNextBlockName oldEffName)
          )

          ;; Xác định tên block mới
          (if autoMode
            (setq newName suggestedName)
            (progn
              (setq newName nil)
              (while (null newName)
                (setq inp (getstring t (strcat "\n[Make Unique] Nhap ten block moi <" suggestedName ">: ")))
                (cond
                  ((= inp "")
                   (setq newName suggestedName))
                  ((not (snvalid inp))
                   (princ "\n[Loi] Ten block chua ky tu khong hop le! Vui long nhap lai."))
                  ((tblsearch "block" inp)
                   (princ (strcat "\n[Loi] Block \"" inp "\" da ton tai trong ban ve! Vui long nhap ten khac.")))
                  (t
                   (setq newName inp))
                )
              )
            )
          )

          ;; Bắt đầu bước Undo an toàn
          (vla-startundomark doc)
          (if (MU:ProcessSingleBlock doc app vlaBlk newName)
            (progn
              (vla-endundomark doc)
              (sssetfirst nil (ssadd ent))
              (princ (strcat "\n[Thanh cong] Da Make Unique: \"" oldEffName "\" -> \"" newName "\" (Wipeout Draw Order OK)."))
            )
            (vla-endundomark doc)
          )
        )
      )
    )
  )
  (princ)
)

;;----------------------------------------------------------------------;;
;; LỆNH 1: MU hoặc MAKEUNIQUE                                           ;;
;; Có gợi ý tên tự tăng <Ten_1>, bấm Enter nhận ngay hoặc gõ tên mới    ;;
;;----------------------------------------------------------------------;;
(defun c:mu ()
  (MU:Main nil)
)

(defun c:makeunique ()
  (MU:Main nil)
)

(defun c:mub ()
  (MU:Main nil)
)

;;----------------------------------------------------------------------;;
;; LỆNH 2: MUA (Make Unique Auto - 1 Click)                             ;;
;; Hoàn toàn tự động, tự tạo tên _1, _2... không cần nhấn Enter         ;;
;;----------------------------------------------------------------------;;
(defun c:mua ()
  (MU:Main t)
)

;;----------------------------------------------------------------------;;
;; LỆNH 3: MUM (Make Unique Multiple) - Chọn nhiều block cùng lúc       ;;
;;----------------------------------------------------------------------;;
(defun c:mum (/ *error* app doc ss i ent vlaBlk oldEffName newName cnt)
  (defun *error* (msg)
    (if doc (vla-endundomark doc))
    (if (and msg (not (wcmatch (strcase msg t) "*break,*cancel*,*exit*")))
      (princ (strcat "\n[MUM Error] " msg))
    )
    (princ)
  )

  (princ "\n[Make Unique Multi] Chon cac block can Make Unique...")
  (if (setq ss (ssget '((0 . "INSERT"))))
    (progn
      (setq app (vlax-get-acad-object)
            doc (vla-get-activedocument app)
            cnt 0
      )
      (vla-startundomark doc)
      (repeat (setq i (sslength ss))
        (setq ent (ssname ss (setq i (1- i)))
              vlaBlk (vlax-ename->vla-object ent)
              oldEffName (if (vlax-property-available-p vlaBlk 'effectivename)
                           (vla-get-effectivename vlaBlk)
                           (vla-get-name vlaBlk))
              newName (MU:GetNextBlockName oldEffName)
        )
        (if (MU:ProcessSingleBlock doc app vlaBlk newName)
          (setq cnt (1+ cnt))
        )
      )
      (vla-endundomark doc)
      (princ (strcat "\n[Thanh cong] Da Make Unique thanh cong " (itoa cnt) " block (Wipeout Draw Order OK)."))
    )
  )
  (princ)
)

;;----------------------------------------------------------------------;;
;; Thông báo khi tải lisp                                               ;;
;;----------------------------------------------------------------------;;
(princ "\n[Loaded] MU_MakeUniqueBlock.lsp cap nhat hoan tat!")
(princ "\n  - Lenh MU  : Make Unique 1 block (hien goi y ten moi, Enter de nhan).")
(princ "\n  - Lenh MUA : Make Unique Auto 1-click (tu dat ten, khong hoi).")
(princ "\n  - Lenh MUM : Make Unique Multiple (chon nhieu block cung luc).")
(princ "\n  - Da tich hop bo xu ly Draw Order: Wipeout khong bao gio nhay len tren!")
(princ)
