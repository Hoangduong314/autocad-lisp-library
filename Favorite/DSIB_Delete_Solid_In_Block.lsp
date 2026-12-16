(defun c:DSIB_V2 (/ *error* doc blocks ss i obj blkName blkDef item count totalDeleted)
  (vl-load-com)
  
  (defun *error* (msg)
    (if (and msg (not (wcmatch (strcase msg) "*BREAK*,*CANCEL*,*EXIT*")))
      (princ (strcat "\nLoi: " msg))
    )
    (princ)
  )

  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object)))
  (setq blocks (vla-get-Blocks doc))
  (setq totalDeleted 0)

  (princ "\nQuet chon cac Block can xoa Hatch Solid: ")
  (if (setq ss (ssget '((0 . "INSERT"))))
    (progn
      (setq i 0)
      (repeat (sslength ss)
        (setq obj (vlax-ename->vla-object (ssname ss i)))
        
        ;; Lay ten that cua Block (Xu ly ca Dynamic Block)
        (setq blkName (vla-get-EffectiveName obj))
        
        ;; Truy cap vao Dinh nghia Block (Block Definition)
        (if (not (vl-catch-all-error-p 
                   (setq blkDef (vl-catch-all-apply 'vla-Item (list blocks blkName)))))
          (progn
            ;; Duyet qua tung doi tuong trong Block Definition
            (vlax-for item blkDef
              (if (and 
                    (= (vla-get-ObjectName item) "AcDbHatch") ; Kiem tra la Hatch
                    (= (strcase (vla-get-PatternName item)) "SOLID") ; Kiem tra Pattern la SOLID
                  )
                (progn
                  ;; Xoa doi tuong
                  (if (not (vl-catch-all-error-p (vl-catch-all-apply 'vla-Delete (list item))))
                    (setq totalDeleted (1+ totalDeleted))
                  )
                )
              )
            )
          )
        )
        (setq i (1+ i))
      )
      
      ;; Regen de cap nhat hien thi
      (vla-Regen doc acAllViewports)
      (princ (strcat "\nHoan thanh! Da xoa tong cong " (itoa totalDeleted) " doi tuong Hatch Solid trong cac Block."))
    )
    (princ "\nKhong co Block nao duoc chon.")
  )
  (princ)
)