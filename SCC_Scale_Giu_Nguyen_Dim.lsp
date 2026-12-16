;; SHARE BY HUYHIEUKTS.COM
;; free lisp from cadviet.com
;;; this lisp was downloaded from http://www.cadviet.com/forum/index.php?showtopic=205&st=740
;;;-------------------------------------------------------------
(defun ss2ent (ss / i Le e) ;;;Convert ss to list of ename
(setq i 0 Le nil)
(repeat (sslength ss) 
    (setq
        e (ssname ss i)
        Le (append Le (list e))
        i (1+ i)
    )
)
Le
)
;;;-------------------------------------------------------------
(defun C:SCC( / ss ssd L k e d dtype dt k0 newdtype) ;;;SCale Constant
(setq
    ss (ssget)
    ssd (ssget "p" '((0 . "DIMENSION")))
    L (ss2ent ss)
)
(command "scale" ss "" pause (setq k (getreal "\nScale factor:")))
(foreach e L
    (setq d (entget e))
    (if (wcmatch (cdr (assoc 0 d)) "TEXT,MTEXT")
        (entmod (subst (cons 40 (/ (cdr (assoc 40 d)) k)) (assoc 40 d) d))
    )
)
(if ssd (progn
    (setq
        e (ssname ssd 0)
        d (entget e)
        dtype (cdr (assoc 3 d))
        dt (tblsearch "dimstyle" dtype)
        k0 (cdr (assoc 144 dt))
        newdtype (strcat dtype "x" (rtos k))
    )
    (setvar "dimlfac" (/ k0 k))
    (if (tblsearch "dimstyle" newdtype)
        (command "dimstyle" "r" newdtype)
        (command "dimstyle" "s" newdtype)
    )
    (command "dimstyle" "a" ssd "")
))
(princ)
)
;;;-------------------------------------------------------------

