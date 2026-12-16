;; free lisp from cadviet.com
;;; this lisp was downloaded from http://www.cadviet.com/forum/index.php?showtopic=62379
(defun c:ist(/ tmp ins)
(grtext -1 "Free from Cadviet @Ketxu")
(vl-load-com)
(command "undo" "be")
(prompt "\nSelect template Text :")
(setq tmp (vlax-ename->vla-object (ssname (ssget ":S" (list (cons 0 "*TEXT"))) 0))
  ins (vlax-3d-point (vlax-get tmp 'InsertionPoint))
)
(prompt "\nSelect all entity to insert text :")
(ssget (list (cons 0 "*LINE")))
(vlax-for item (vla-get-ActiveSelectionSet (vla-get-ActiveDocument (vlax-get-acad-object)))
(vla-move
(vla-copy tmp)
ins
(vlax-3d-point
  ((lambda(x / p1 p2)
   (vla-getboundingbox x 'p1 'p2)
   (mapcar  '(lambda (a B) (* 0.5 (+ a B)))
   (vlax-safearray->list p1) (vlax-safearray->list p2))
  ) item)
)
)
(vla-put-TextString
(vlax-ename->vla-object (entlast))
(rtos
(cond  ((= (vla-get-ObjectName item) "AcDbLine")(vla-get-Length item))
   ((zerop (vla-get-Area item))(vla-get-Length item))
   (T (vla-get-Area item))
)
2 0)
)  
)
(command "undo" "en")
)

