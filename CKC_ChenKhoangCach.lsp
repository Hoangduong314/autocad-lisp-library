;; free lisp from cadviet.com
;;; this lisp was downloaded from http://www.cadviet.com/forum/index.php?showtopic=12179
(defun c:ckc()
(setq po1 (getpoint "\n Pick diem dau :") S 0 i 0)
(while 
(setq po2 (getpoint po1 "\n Pick diem tiep theo de tinh khoang cach/ Enter de ket thuc :"))
(setq S (+ S (distance po1 po2)) po1 po2)
)
(alert (strcat "Tong S = " (rtos S)))
(princ)
)
