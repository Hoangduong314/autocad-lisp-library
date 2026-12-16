;;; ==========================================================================
;;; LWBL_Lineweight by Layer.lsp
;;; Lenh: LWBL (Lineweight ByLayer) / LINEWEIGHTBYLAYER
;;;
;;; Chuc nang:
;;; - Doi toan bo Lineweight (be day net) cua cac doi tuong trong ban ve
;;;   ve trang thai ByLayer (-1 / acLnWtByLayer).
;;; - Ap dung cho: ModelSpace, tat ca cac Layout (PaperSpace), tat ca cac
;;;   Block (bao gom Dynamic Block va Attribute ben trong Block).
;;; - Xu ly luon ghi de Lineweight cua Dimension (Dim/Ext line) va MLeader.
;;; - Loai tru an toan: Khong can thiep vao Xref, khoi phu thuoc Xref,
;;;   khoi noi bo Dimension (*D*) va Viewport he thong.
;;; - Tu dong mo khoa tam thoi cac Layer bi Lock va khoi phuc lai sau khi xong.
;;; - Ho tro Undo 1 buoc duy nhat (Ctrl + Z).
;;; ==========================================================================

(vl-load-com)

;; --------------------------------------------------------------------------
;; Helper: Dua Lineweight cua 1 doi tuong (VLA-OBJECT) ve ByLayer (-1)
;; Tra ve T neu doi tuong co thay doi, nil neu da la ByLayer hoac bo qua
;; --------------------------------------------------------------------------
(defun LWBL:SetEntityByLayer (obj / changed objName lw dlw elw llw)
  (setq changed nil)
  (if (and obj
           (vlax-write-enabled-p obj)
           (vlax-property-available-p obj 'Lineweight T))
    (progn
      (setq objName (vla-get-ObjectName obj))
      ;; Bo qua Viewport he thong
      (if (/= objName "AcDbViewport")
        (progn
          ;; 1. Doi Lineweight chinh cua doi tuong ve ByLayer (-1)
          (setq lw (vl-catch-all-apply 'vla-get-Lineweight (list obj)))
          (if (and (not (vl-catch-all-error-p lw)) (/= lw -1))
            (if (not (vl-catch-all-error-p (vl-catch-all-apply 'vla-put-Lineweight (list obj -1))))
              (setq changed T)
            )
          )

          ;; 2. Neu la Dimension: xoa ghi de DimensionLineWeight / ExtensionLineWeight neu co
          (if (wcmatch objName "AcDb*Dimension")
            (progn
              (if (vlax-property-available-p obj 'DimensionLineWeight T)
                (progn
                  (setq dlw (vl-catch-all-apply 'vla-get-DimensionLineWeight (list obj)))
                  (if (and (not (vl-catch-all-error-p dlw)) (not (member dlw '(-1 -2))))
                    (if (not (vl-catch-all-error-p (vl-catch-all-apply 'vla-put-DimensionLineWeight (list obj -1))))
                      (setq changed T)
                    )
                  )
                )
              )
              (if (vlax-property-available-p obj 'ExtensionLineWeight T)
                (progn
                  (setq elw (vl-catch-all-apply 'vla-get-ExtensionLineWeight (list obj)))
                  (if (and (not (vl-catch-all-error-p elw)) (not (member elw '(-1 -2))))
                    (if (not (vl-catch-all-error-p (vl-catch-all-apply 'vla-put-ExtensionLineWeight (list obj -1))))
                      (setq changed T)
                    )
                  )
                )
              )
            )
          )

          ;; 3. Neu la MLeader: xoa ghi de LeaderLineWeight neu co
          (if (= objName "AcDbMLeader")
            (if (vlax-property-available-p obj 'LeaderLineWeight T)
              (progn
                (setq llw (vl-catch-all-apply 'vla-get-LeaderLineWeight (list obj)))
                (if (and (not (vl-catch-all-error-p llw)) (not (member llw '(-1 -2))))
                  (if (not (vl-catch-all-error-p (vl-catch-all-apply 'vla-put-LeaderLineWeight (list obj -1))))
                    (setq changed T)
                  )
                )
              )
            )
          )
        )
      )
    )
  )
  changed
)

;; --------------------------------------------------------------------------
;; Lenh chinh: LWBL
;; --------------------------------------------------------------------------
(defun c:LWBL ( / *error* *doc* *blocks* *layers* oldCmd lockedLayers
                  blk blkName obj atts totalCount changedCount blkCount)

  ;; Ham quan ly loi va khoi phuc trang thai ban dau
  (defun *error* (msg)
    (if lockedLayers
      (foreach lay lockedLayers
        (vl-catch-all-apply 'vla-put-Lock (list lay :vlax-true))
      )
    )
    (if oldCmd (setvar "CMDECHO" oldCmd))
    (if *doc* (vla-EndUndoMark *doc*))
    (if (and msg (not (member msg '("Function cancelled" "quit / exit abort"))))
      (princ (strcat "\n[LWBL] Loi: " msg))
    )
    (princ)
  )

  (setq *doc*    (vla-get-ActiveDocument (vlax-get-acad-object))
        *blocks* (vla-get-Blocks *doc*)
        *layers* (vla-get-Layers *doc*)
        oldCmd   (getvar "CMDECHO")
  )
  (setvar "CMDECHO" 0)
  (vla-StartUndoMark *doc*)

  (princ "\n>> [LWBL] Dang chuyen toan bo Lineweight trong ban ve ve ByLayer...")

  ;; 1. Mo khoa tam thoi cac Layer bi Lock (bo qua Xref Layer co '|')
  (setq lockedLayers '())
  (vlax-for lay *layers*
    (if (and (= (vla-get-Lock lay) :vlax-true)
             (not (wcmatch (vla-get-Name lay) "*|*")))
      (progn
        (setq lockedLayers (cons lay lockedLayers))
        (vl-catch-all-apply 'vla-put-Lock (list lay :vlax-false))
      )
    )
  )

  ;; 2. Duyet ModelSpace, PaperSpace (Layouts) va tat ca Block definitions
  (setq totalCount   0
        changedCount 0
        blkCount     0
  )

  (vlax-for blk *blocks*
    (setq blkName (vla-get-Name blk))
    ;; Loai tru:
    ;; - Xref (IsXRef = true)
    ;; - Khoi phu thuoc Xref (ten chua '|')
    ;; - Khoi noi bo cua Dimension (*D*)
    (if (and (= (vla-get-IsXRef blk) :vlax-false)
             (not (wcmatch blkName "*|*"))
             (not (wcmatch (strcase blkName) "`*D*")))
      (progn
        (setq blkCount (1+ blkCount))
        (vlax-for obj blk
          (setq totalCount (1+ totalCount))
          (if (LWBL:SetEntityByLayer obj)
            (setq changedCount (1+ changedCount))
          )

          ;; Xu ly cac Attribute (ATTRIB) di kem BlockReference / MInsertBlock
          (if (and (vlax-property-available-p obj 'HasAttributes)
                   (= (vla-get-HasAttributes obj) :vlax-true))
            (progn
              (setq atts (vl-catch-all-apply 'vlax-invoke (list obj 'GetAttributes)))
              (if (and (not (vl-catch-all-error-p atts)) (listp atts))
                (foreach att atts
                  (setq totalCount (1+ totalCount))
                  (if (LWBL:SetEntityByLayer att)
                    (setq changedCount (1+ changedCount))
                  )
                )
              )
            )
          )
        )
      )
    )
  )

  ;; 3. Khoi phuc trang thai Lock cho cac Layer ban dau
  (if lockedLayers
    (foreach lay lockedLayers
      (vl-catch-all-apply 'vla-put-Lock (list lay :vlax-true))
    )
  )

  ;; 4. Ket thuc UndoMark, Regen va bao cao ket qua
  (vla-EndUndoMark *doc*)
  (vla-Regen *doc* (if (boundp 'acAllViewports) acAllViewports 1))
  (setvar "CMDECHO" oldCmd)

  (princ "\n========================================================")
  (princ (strcat "\n>> HOAN TAT [LWBL]: Da quet " (itoa totalCount)
                 " doi tuong trong " (itoa blkCount) " khong gian/Block."))
  (princ (strcat "\n>> So doi tuong da chuyen Lineweight ve ByLayer: " (itoa changedCount) "."))
  (if lockedLayers
    (princ (strcat "\n>> Da mo khoa tam thoi va khoi phuc " (itoa (length lockedLayers)) " Layer bi Lock."))
  )
  (princ "\n========================================================\n")
  (princ)
)

;; Lenh phu day du
(defun c:LINEWEIGHTBYLAYER () (c:LWBL))

(princ "\n>> Da load LWBL_Lineweight by Layer.lsp thanh cong! Go lenh [ LWBL ] de su dung.")
(princ)
