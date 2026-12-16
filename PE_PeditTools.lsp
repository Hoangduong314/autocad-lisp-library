Noi line,arc thanh` pline.Lenh la` nn

(defun c:nn (/ tdt ssdt sodt index)
(defun ObjName (ssdt /)
(cdr (assoc '0 (entget ssdt)))
)
(defun MoPL (ssdt /)
(= (cdr (assoc '70 (entget ssdt))) 0)
)
(defun NoiPL (ssdt /)
(if (MoPL ssdt)
(command ".PEDIT" ssdt "J" "All" "" "X")
)
)
(defun NoiLC (ssdt /)
(command ".PEDIT" ssdt "Y" "J" "All" "" "X")
)
(setq
tdt (ssget)
sodt (sslength tdt)
index 0
)
(repeat sodt
(setq
ssdt (ssname tdt index)
index (1+ index)
)
(if (or (= (Objname ssdt) "LWPOLYLINE")
(= (Objname ssdt) "POLYLINE")
)
(NoiPL ssdt)
)
(if (or (= (Objname ssdt) "LINE") (= (Objname ssdt) "ARC"))
(NoiLC ssdt)
)
)
(princ)
)
--------------------------
(defun c:dem ()  
(if (setq ss (ssget "P"))   
 (entmake      
(list	
(cons 0 "TEXT")	
(cons 1 (itoa (sslength ss)))	
(cons 10 (setq p (getpoint "\nVao diem chen text ket qua: ")))	
(cons 40 (getdist p "\nChieu cao text ket qua: "))      
)    
)   
 (alert "\nKhong co doi tuong nao duoc chon")  )  
(princ)
)

     
