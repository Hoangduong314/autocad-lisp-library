;; free lisp from cadviet.com
;;; this lisp was downloaded from http://www.cadviet.com/forum/index.php?showtopic=11532&st=0&p=64432&#entry64432
; FTD-> FixTextDimension
(defun c:FTD  (/ ss ent str entdata)
  (vl-load-com)
  (princ "\n Chon duong kich thuoc :")
  (if (setq ss (ssget '((0 . "DIMENSION"))))
    (foreach ent  (vl-remove-if 'listp (mapcar 'cadr (ssnamex ss)))
      (setq str (TextDimension ent)
	    entdata (entget ent)
	    entdata (subst (cons 1 str) (assoc 1 entdata) entdata)
	    )
      (entmod entdata)
      )
    (princ "\nKhong phai duong kich thuoc!"))
  (princ))

(defun TextDimension (dim / str)
  (setq str "")
  (vlax-for item
	    (vla-item (vla-get-blocks
			(vla-get-activedocument (vlax-get-acad-object))
		      )
		      (cdr (assoc 2 (entget dim)))
	    )
    (if	(vlax-property-available-p item 'Textstring)
      (setq str (vla-get-textstring item))
    )
  )
  str
)

