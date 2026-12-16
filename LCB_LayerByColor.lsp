;;; ==========================================================================
;;; LCB_LayerByColor.lsp
;;; Tách các đối tượng trên cùng 1 Layer nhưng khác Màu sắc / Kiểu đường (Linetype)
;;; sang các Layer mới theo quy tắc: <TênLayerGốc>_<Màu>_<KiểuĐường>
;;; và ép toàn bộ thuộc tính hiển thị của đối tượng về ByLayer 100%.
;;; Rất hữu ích khi chuẩn bị file CAD để Link/Import vào Revit (quản lý bằng VG).
;;;
;;; Lệnh tắt: LCB (hoặc TACHLAYER)
;;; ==========================================================================

(vl-load-com)

;; Hàm làm sạch tên Layer (thay thế các ký tự không hợp lệ trong AutoCAD bằng "-")
(defun LCB:SanitizeLayerName (str / badChars i ch res)
  (setq badChars '("<" ">" "/" "\\" "\"" ":" ";" "?" "*" "|" "," "=" "`")
        res      ""
        i        1
  )
  (while (<= i (strlen str))
    (setq ch (substr str i 1))
    (if (member ch badChars)
      (setq res (strcat res "-"))
      (setq res (strcat res ch))
    )
    (setq i (1+ i))
  )
  res
)

;; Hàm giải mã màu TrueColor (DXF 420) sang chuỗi "RGB-R-G-B"
(defun LCB:TrueColorToString (tc / r g b)
  (setq r (lsh (logand tc 16711680) -16)
        g (lsh (logand tc 65280) -8)
        b (logand tc 255)
  )
  (strcat "RGB-" (itoa r) "-" (itoa g) "-" (itoa b))
)

;; Hàm tạo Layer mới kế thừa thuộc tính từ Layer gốc nhưng gán Màu & Linetype mới
(defun LCB:GetOrCreateLayer (newLayName origLayName aciColor trueColor ltype / origEnt origData plotFlag lw newLayData existingEnt existingData)
  (if (not (tblsearch "LAYER" newLayName))
    (progn
      (setq origEnt  (tblobjname "LAYER" origLayName)
            origData (if origEnt (entget origEnt) nil)
            plotFlag (if (and origData (assoc 290 origData)) (cdr (assoc 290 origData)) 1)
            lw       (if (and origData (assoc 370 origData)) (cdr (assoc 370 origData)) -3)
      )
      (if (not (and aciColor (<= 1 aciColor 255)))
        (setq aciColor 7)
      )
      (if (or (not ltype) (not (tblsearch "LTYPE" ltype)))
        (setq ltype "Continuous")
      )
      (setq newLayData
        (append
          (list
            '(0 . "LAYER")
            '(100 . "AcDbSymbolTableRecord")
            '(100 . "AcDbLayerTableRecord")
            (cons 2 newLayName)
            '(70 . 0)
            (cons 62 aciColor)
          )
          (if trueColor (list (cons 420 trueColor)) nil)
          (list
            (cons 6 ltype)
            (cons 290 plotFlag)
            (cons 370 lw)
          )
        )
      )
      (entmake newLayData)
      T ; Trả về T nếu vừa tạo mới Layer
    )
    nil ; Layer đã tồn tại
  )
)

;; Hàm đưa đối tượng về Layer đích và ép TOÀN BỘ thuộc tính hiển thị về ByLayer
(defun LCB:ApplyByLayerToEntity (ent targetLay / elst objType vlaObj subEnt subElst)
  (setq elst    (entget ent)
        objType (cdr (assoc 0 elst))
  )

  ;; 1. Cập nhật trực tiếp mã DXF qua entmod:
  ;; Loại bỏ các mã ghi đè: 62 (Color), 420 (TrueColor), 430 (ColorBook),
  ;; 6 (Linetype), 370 (Lineweight), 440 (Transparency), 347 (Material)
  (setq elst (vl-remove-if '(lambda (x) (member (car x) '(62 420 430 6 370 440 347))) elst))
  (setq elst (subst (cons 8 targetLay) (assoc 8 elst) elst))
  (setq elst
    (append elst
      (list
        '(62 . 256)       ; Color = ByLayer
        '(6 . "BYLAYER")  ; Linetype = ByLayer
        '(370 . -1)       ; Lineweight = ByLayer
      )
    )
  )
  (entmod elst)

  ;; 2. Ép thuộc tính thông qua ActiveX (VLA) để đảm bảo 100% hiển thị ByLayer trên bảng Properties
  (if (setq vlaObj (vl-catch-all-apply 'vlax-ename->vla-object (list ent)))
    (if (not (vl-catch-all-error-p vlaObj))
      (progn
        (vl-catch-all-apply 'vla-put-Layer (list vlaObj targetLay))
        (vl-catch-all-apply 'vla-put-Color (list vlaObj 256))                   ; acByLayer
        (vl-catch-all-apply 'vla-put-Linetype (list vlaObj "ByLayer"))
        (vl-catch-all-apply 'vla-put-Lineweight (list vlaObj -1))               ; acLnWtByLayer
        (vl-catch-all-apply 'vla-put-EntityTransparency (list vlaObj "ByLayer"))
        (vl-catch-all-apply 'vla-put-Material (list vlaObj "ByLayer"))
        (if (= (getvar "PSTYLEMODE") 0)
          (vl-catch-all-apply 'vla-put-PlotStyleName (list vlaObj "ByLayer"))
        )

        ;; Nếu là Dimension / Leader: đưa cả màu đường gióng, đường kích thước, chữ về ByLayer
        (if (wcmatch objType "*DIMENSION*,LEADER")
          (progn
            (vl-catch-all-apply 'vla-put-DimensionLineColor (list vlaObj 256))
            (vl-catch-all-apply 'vla-put-ExtensionLineColor (list vlaObj 256))
            (vl-catch-all-apply 'vla-put-TextColor (list vlaObj 256))
          )
        )
      )
    )
  )

  ;; 3. Xử lý các đỉnh VERTEX nếu là POLYLINE cũ (2D/3D Heavy Polyline)
  (if (= objType "POLYLINE")
    (progn
      (setq subEnt (entnext ent))
      (while (and subEnt
                  (setq subElst (entget subEnt))
                  (/= (cdr (assoc 0 subElst)) "SEQEND"))
        (setq subElst (vl-remove-if '(lambda (x) (member (car x) '(62 420 430 6 370 440))) subElst))
        (setq subElst (subst (cons 8 targetLay) (assoc 8 subElst) subElst))
        (setq subElst (append subElst '((62 . 256) (6 . "BYLAYER") (370 . -1))))
        (entmod subElst)
        (setq subEnt (entnext subEnt))
      )
      (if subEnt (entupd ent))
    )
  )
)

;; Hàm xử lý 1 đối tượng đơn lẻ, trả về (cons movedFlag createdLayerFlag)
(defun LCB:ProcessEntity (ent / elst objType origLay origLayEnt origLayData
                                layACI layTC layLT entACI entTC entLT
                                hasTCOverride hasACIOverride hasLTOverride
                                colorTag ltTag targetACI targetTC targetLT
                                newLayName createdNew moved)
  (setq elst    (entget ent)
        objType (cdr (assoc 0 elst))
        origLay (cdr (assoc 8 elst))
  )
  ;; Bỏ qua Viewport và các đối tượng thuộc Xref Layer (có ký tự "|")
  (if (and origLay
           (/= objType "VIEWPORT")
           (not (vl-string-search "|" origLay)))
    (progn
      (setq origLayEnt  (tblobjname "LAYER" origLay)
            origLayData (if origLayEnt (entget origLayEnt) nil)
            layACI      (if (and origLayData (assoc 62 origLayData))
                          (abs (cdr (assoc 62 origLayData)))
                          7
                        )
            layTC       (if origLayData (cdr (assoc 420 origLayData)) nil)
            layLT       (if (and origLayData (assoc 6 origLayData))
                          (cdr (assoc 6 origLayData))
                          "Continuous"
                        )
            entACI      (cdr (assoc 62 elst))
            entTC       (cdr (assoc 420 elst))
            entLT       (cdr (assoc 6 elst))
      )

      ;; Kiểm tra đối tượng có ghi đè Màu sắc hoặc Kiểu đường khác với Layer gốc hay không
      (setq hasTCOverride  (and entTC (/= entTC layTC))
            hasACIOverride (and (not entTC)
                                entACI
                                (> entACI 0)
                                (< entACI 256)
                                (or layTC (/= entACI layACI)))
            hasLTOverride  (and entLT
                                (not (member (strcase entLT) '("BYLAYER" "BYBLOCK")))
                                (/= (strcase entLT) (strcase layLT)))
      )

      (if (or hasTCOverride hasACIOverride hasLTOverride)
        (progn
          ;; 1. Xác định hậu tố Màu sắc (<Màu>) và màu gán cho Layer mới
          (cond
            (entTC
              (setq colorTag  (LCB:TrueColorToString entTC)
                    targetACI (if (and entACI (< 0 entACI 256)) entACI layACI)
                    targetTC  entTC
              )
            )
            ((and entACI (< 0 entACI 256))
              (setq colorTag  (strcat "C" (itoa entACI))
                    targetACI entACI
                    targetTC  nil
              )
            )
            (layTC
              (setq colorTag  (LCB:TrueColorToString layTC)
                    targetACI layACI
                    targetTC  layTC
              )
            )
            (T
              (setq colorTag  (strcat "C" (itoa layACI))
                    targetACI layACI
                    targetTC  nil
              )
            )
          )

          ;; 2. Xác định hậu tố Kiểu đường (<KiểuĐường>) và Linetype gán cho Layer mới
          (if (and entLT (not (member (strcase entLT) '("BYLAYER" "BYBLOCK"))))
            (setq targetLT entLT)
            (setq targetLT layLT)
          )
          (setq ltTag (LCB:SanitizeLayerName (strcase targetLT)))

          ;; 3. Đặt tên Layer mới theo đúng cấu trúc: <TênLayerGốc>_<Màu>_<KiểuĐường>
          ;; Ví dụ: 0_C1_HIDDEN, A-WALL_C2_CONTINUOUS
          (setq newLayName (LCB:SanitizeLayerName (strcat origLay "_" colorTag "_" ltTag)))
          (setq createdNew (LCB:GetOrCreateLayer newLayName origLay targetACI targetTC targetLT))
          (LCB:ApplyByLayerToEntity ent newLayName)
          (setq moved T)
        )
        (progn
          ;; Cùng màu và kiểu đường với Layer gốc -> Giữ nguyên trên Layer gốc, ép toàn bộ thuộc tính về ByLayer
          (LCB:ApplyByLayerToEntity ent origLay)
          (setq moved nil
                createdNew nil
          )
        )
      )
      (cons moved createdNew)
    )
    nil
  )
)

;; Lệnh chính: LCB
(defun c:LCB ( / *error* doc ss i ent res movedCount newLayCount totalCount
                 lockedLayers lay tbl ans procBlocks blkDef subEnt attEnt attElst
                 oldCmdecho oldSetByLayerMode)

  (defun *error* (msg)
    ;; Khôi phục lại trạng thái khóa cho các Layer đã mở khóa tạm thời
    (foreach layName lockedLayers
      (if (setq lay (tblobjname "LAYER" layName))
        (entmod (subst (cons 70 (logior (cdr (assoc 70 (entget lay))) 4))
                       (assoc 70 (entget lay))
                       (entget lay)))
      )
    )
    (if oldSetByLayerMode (setvar "SETBYLAYERMODE" oldSetByLayerMode))
    (if oldCmdecho (setvar "CMDECHO" oldCmdecho))
    (if doc (vla-EndUndoMark doc))
    (if (and msg (not (wcmatch (strcase msg) "*BREAK*,*CANCEL*,*EXIT*")))
      (princ (strcat "\n[Lỗi]: " msg))
    )
    (princ)
  )

  (setq doc               (vla-get-ActiveDocument (vlax-get-acad-object))
        oldCmdecho        (getvar "CMDECHO")
        oldSetByLayerMode (getvar "SETBYLAYERMODE")
  )
  (vla-StartUndoMark doc)
  (setvar "CMDECHO" 0)

  (princ "\n=== TÁCH LAYER THEO MÀU SẮC + KIỂU ĐƯỜNG & ÉP VỀ BYLAYER (LCB) ===")
  (princ "\nQuét chọn các đối tượng cần xử lý [Nhấn Enter để chọn toàn bộ bản vẽ]: ")
  (setq ss (ssget))

  ;; Nếu người dùng nhấn Enter mà không chọn -> hỏi xác nhận chọn toàn bộ bản vẽ
  (if (not ss)
    (progn
      (initget "Yes No")
      (setq ans (getkword "\nBạn có muốn xử lý TOÀN BỘ đối tượng trong bản vẽ không? [Yes/No] <Yes>: "))
      (if (or (null ans) (= ans "Yes"))
        (setq ss (ssget "_X" '((0 . "~VIEWPORT"))))
      )
    )
  )

  (if ss
    (progn
      ;; Tùy chọn xử lý luôn các đối tượng con nằm bên trong Block
      (initget "Yes No")
      (setq procBlocks (getkword "\nBạn có muốn xử lý luôn các đối tượng bên trong Block không? [Yes/No] <Yes>: "))
      (if (null procBlocks) (setq procBlocks "Yes"))

      ;; 1. Mở khóa tạm thời các Layer đang bị khóa để tránh lỗi khi chuyển Layer
      (setq lockedLayers nil
            tbl nil
      )
      (while (setq tbl (tblnext "LAYER" (not tbl)))
        (if (= (logand (cdr (assoc 70 tbl)) 4) 4)
          (progn
            (setq lockedLayers (cons (cdr (assoc 2 tbl)) lockedLayers))
            (setq lay (tblobjname "LAYER" (cdr (assoc 2 tbl))))
            (entmod (subst (cons 70 (- (cdr (assoc 70 (entget lay))) 4))
                           (assoc 70 (entget lay))
                           (entget lay)))
          )
        )
      )

      ;; 2. Nếu người dùng chọn xử lý bên trong Block Definitions -> tách Layer cho cả các đối tượng trong Block
      (if (= procBlocks "Yes")
        (progn
          (setq blkDef nil)
          (while (setq blkDef (tblnext "BLOCK" (not blkDef)))
            ;; Bỏ qua các Block hệ thống (*Model_Space, *Paper_Space...) và Xref
            (if (and (not (wcmatch (cdr (assoc 2 blkDef)) "`**"))
                     (= (logand (cdr (assoc 70 blkDef)) 4) 0)
                     (= (logand (cdr (assoc 70 blkDef)) 1) 0))
              (progn
                (setq subEnt (cdr (assoc -2 blkDef)))
                (while subEnt
                  (LCB:ProcessEntity subEnt)
                  (setq subEnt (entnext subEnt))
                )
              )
            )
          )
        )
      )

      ;; 3. Duyệt qua từng đối tượng trong tập chọn để tách Layer mới và đưa về ByLayer
      (setq i           0
            totalCount  (sslength ss)
            movedCount  0
            newLayCount 0
      )
      (while (< i totalCount)
        (setq ent (ssname ss i)
              res (LCB:ProcessEntity ent)
        )
        (if res
          (progn
            (if (car res) (setq movedCount (1+ movedCount)))
            (if (cdr res) (setq newLayCount (1+ newLayCount)))
          )
        )

        ;; Nếu là Block có Attribute (ATTRIB), xử lý luôn các Attribute đi kèm
        (if (and (= (cdr (assoc 0 (entget ent))) "INSERT")
                 (= (cdr (assoc 66 (entget ent))) 1))
          (progn
            (setq attEnt (entnext ent))
            (while (and attEnt
                        (setq attElst (entget attEnt))
                        (/= (cdr (assoc 0 attElst)) "SEQEND"))
              (if (= (cdr (assoc 0 attElst)) "ATTRIB")
                (LCB:ProcessEntity attEnt)
              )
              (setq attEnt (entnext attEnt))
            )
          )
        )
        (setq i (1+ i))
      )

      ;; 4. Chạy thêm lệnh chuẩn _.-SETBYLAYER của AutoCAD trên tập chọn để quét sạch mọi
      ;; ghi đè nội bộ (MText, Hatch, Dimension, MLeader, ByBlock...) về ByLayer 100%
      (if oldSetByLayerMode
        (setvar "SETBYLAYERMODE" 255) ; Bật tất cả: Color, Linetype, Lineweight, Material, PlotStyle, Transparency, ByBlock
      )
      (vl-cmdf "_.-SETBYLAYER" ss "" "_Yes" (if (= procBlocks "Yes") "_Yes" "_No"))

      ;; 5. Khôi phục lại trạng thái khóa cho các Layer
      (foreach layName lockedLayers
        (if (setq lay (tblobjname "LAYER" layName))
          (entmod (subst (cons 70 (logior (cdr (assoc 70 (entget lay))) 4))
                         (assoc 70 (entget lay))
                         (entget lay)))
        )
      )

      (vla-Regen doc acAllViewports)

      (princ (strcat "\n------------------------------------------------------------"
                     "\n[Hoàn tất] Đã xử lý: " (itoa totalCount) " đối tượng."
                     "\n - Số Layer mới được tạo thêm: " (itoa newLayCount)
                     "\n - Số đối tượng được tách sang Layer mới: " (itoa movedCount)
                     "\n - Đảm bảo 100% thuộc tính hiển thị đã chuyển về ByLayer!"
                     "\n------------------------------------------------------------"))
    )
    (princ "\n[Thông báo] Đã hủy chọn đối tượng.")
  )

  (if oldSetByLayerMode (setvar "SETBYLAYERMODE" oldSetByLayerMode))
  (setvar "CMDECHO" oldCmdecho)
  (vla-EndUndoMark doc)
  (princ)
)

;; Lệnh phụ dễ nhớ
(defun c:TACHLAYER () (c:LCB))

(princ "\nĐã tải Lisp! Gõ LCB (hoặc TACHLAYER) để tách Layer theo Màu + Kiểu đường và ép về ByLayer.")
(princ)
