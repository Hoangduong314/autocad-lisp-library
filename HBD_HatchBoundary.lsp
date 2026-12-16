;;; ============================================================================
;;; HBD_HatchBoundary.lsp
;;; Tao hang loat duong bao (Boundary - Polyline) cho cac doi tuong Hatch duoc chon.
;;; Lenh: HBD
;;; ============================================================================

(defun c:HBD (/ *error* acdoc oldCmd ss i total ent lastEnt newEnt curEnt
                okCount failCount bndCount curBnd clay clayData)
  (vl-load-com)
  (setq acdoc (vla-get-ActiveDocument (vlax-get-acad-object)))
  (setq oldCmd (getvar "CMDECHO"))

  (defun *error* (msg)
    (while (> (getvar "CMDACTIVE") 0)
      (command)
    )
    (if oldCmd (setvar "CMDECHO" oldCmd))
    (if acdoc
      (vl-catch-all-apply 'vla-EndUndoMark (list acdoc))
    )
    (if (and msg (not (wcmatch (strcase msg) "*BREAK*,*CANCEL*,*EXIT*")))
      (princ (strcat "\nLoi: " msg))
    )
    (princ)
  )

  ;; Kiem tra layer hien tai co bi khoa khong
  (setq clay (getvar "CLAYER"))
  (setq clayData (tblsearch "LAYER" clay))
  (if (and clayData (/= 0 (logand 4 (cdr (assoc 70 clayData)))))
    (progn
      (princ (strcat "\nLayer hien tai \"" clay "\" dang bi khoa (Locked). Hay mo khoa truoc khi chay lenh."))
      (princ)
    )
    (progn
      (princ "\nChon cac doi tuong Hatch can tao boundary: ")
      (if (setq ss (ssget '((0 . "HATCH"))))
        (progn
          (setvar "CMDECHO" 0)
          (vla-StartUndoMark acdoc)

          (setq total     (sslength ss)
                i         0
                okCount   0
                failCount 0
                bndCount  0
          )

          (while (< i total)
            (setq ent     (ssname ss i)
                  lastEnt (entlast)
                  curBnd  0
            )

            ;; Dung -HATCHEDIT -> Boundary -> Polyline -> No associate
            (vl-catch-all-apply
              'vl-cmdf
              (list "._-HATCHEDIT" ent "_B" "_P" "_N")
            )

            ;; Dam bao thoat lenh neu -HATCHEDIT bi ket giua chung
            (while (> (getvar "CMDACTIVE") 0)
              (command)
            )

            ;; Dem so luong boundary (Polyline) vua duoc tao (bao gom ca island)
            (setq curEnt (if lastEnt (entnext lastEnt) (entnext)))
            (while curEnt
              (setq curBnd (1+ curBnd))
              (setq curEnt (entnext curEnt))
            )

            (if (> curBnd 0)
              (progn
                (setq okCount  (1+ okCount))
                (setq bndCount (+ bndCount curBnd))
              )
              (setq failCount (1+ failCount))
            )

            (setq i (1+ i))
          )

          (vla-EndUndoMark acdoc)
          (setvar "CMDECHO" oldCmd)

          (princ
            (strcat
              "\nHoan tat: Da tao "
              (itoa bndCount)
              " boundary cho "
              (itoa okCount)
              "/"
              (itoa total)
              " hatch."
            )
          )
          (if (> failCount 0)
            (princ (strcat " (" (itoa failCount) " hatch khong tao duoc boundary)"))
          )
        )
        (princ "\nKhong co doi tuong Hatch nao duoc chon.")
      )
    )
  )
  (princ)
)

(princ "\nDa tai HBD_HatchBoundary.lsp - Go lenh HBD de tao boundary hang loat cho Hatch.")
(princ)
