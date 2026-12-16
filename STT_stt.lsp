;; free lisp from cadviet.com
;;; this lisp was downloaded from http://www.cadviet.com/forum/topic/22702-danh-so-thu-tu-cho-text-thuoc-tinh/
(defun C:STT (/ i Ti DMZLAST GiaSo1 ST1)
  (if (not GiaSo) (setq GiaSo 1))
  (if (not ST) (setq ST 1))
  (setq DMZLAST (getvar "Dimzin"))
  (setvar "Dimzin" 8)
  (setq GiaSo1 (getreal (strcat  "- Nhap gia so <" (rtos GiaSo 2) ">: "))
		ST1 (getreal (strcat"\nGia tri so dau tien <" (rtos ST 2) ">: "))
		i 0)
  (if GiaSo1 (setq GiaSo Giaso1))
  (if ST1 (setq ST ST1))
	  (while (setq Ti (nentsel (strcat "\nChon text thu " (rtos (1+ i) 2))))
			(if	(= i 0)
				(thai-entmod-entsel 1 (rtos ST 2) Ti)
				(progn
					(if	(not (acet-sys-shift-down))
						(setq ST (+ ST GiaSo))
						(setq ST (- ST GiaSo))
					);if
					(princ (strcat ": " (rtos ST 2)))
					(thai-entmod-entsel 1 (rtos ST 2) Ti)
					);progn
				);if
				(setq i (1+ i))
			);while
	  (setvar "Dimzin" DMZLAST)
  (prompt " - End")
  (princ)
  );end STT
(defun thai-entmod-entsel (code value obj / RES)
	(setq RES (entget (car obj)))
	(entmod (subst (cons code value) (assoc code RES) RES))
)