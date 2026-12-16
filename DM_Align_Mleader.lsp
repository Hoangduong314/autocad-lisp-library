(defun c: DM (/ ent lsp p1 p2 pt1 pt2 pt3 ss)
  (while (and (setq ss (ssget '((0 . "MULTILEADER"))))
              (setq p1 (getpoint "\nSpecify first point: "))
              (setq p2 (getpoint "\nSpecify second point: " p1)))
    (foreach ent  (vl-remove-if 'listp (mapcar 'cadr (ssnamex ss)))
      (setq lsp (mapcar 'cdr (vl-remove-if-not '(lambda (x) (eq 10 (car x))) (entget ent)))
            pt1 (car lsp)
            pt2 (cadr lsp))
      
      ; Calculate the intersection with a horizontal line through pt2
      (setq pt3 (inters p1 p2 (list (car pt2) (cadr pt2) (+ (car pt2) 1e6) (cadr pt2))))
      
      (and (not (null pt3))
           (vla-put-DoglegLength (vlax-ename->vla-object ent) (distance pt2 pt3))))
  (princ))
