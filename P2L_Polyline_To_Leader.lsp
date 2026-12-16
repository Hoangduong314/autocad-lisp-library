(defun c:P2L (/ ss i ent elist pts)
  (vl-load-com)
  
  ;; 1. Kiem tra cac doi tuong da duoc chon truoc (Pickfirst), chi lay Polyline
  (setq ss (ssget "_I" '((0 . "*POLYLINE"))))
  
  ;; 2. Neu chua chon gi, yeu cau nguoi dung quet chon
  (if (not ss)
    (progn
      (prompt "\nChon cac Polyline can chuyen thanh Leader: ")
      (setq ss (ssget '((0 . "*POLYLINE"))))
    )
  )
  
  ;; 3. Xu ly danh sach cac doi tuong duoc chon
  (if ss
    (progn
      (setvar "CMDECHO" 0)
      (setq i 0)
      
      ;; Lap qua tung Polyline trong tap hop
      (while (< i (sslength ss))
        (setq ent (ssname ss i))
        (setq elist (entget ent))
        
        ;; Lay toa do cac dinh cua Polyline hien tai
        (setq pts '())
        (foreach item elist
          (if (= (car item) 10)
            (setq pts (append pts (list (cdr item))))
          )
        )
        
        ;; Tien hanh ve Leader neu Polyline co it nhat 2 dinh
        (if (>= (length pts) 2)
          (progn
            (command "_.LEADER")
            (foreach pt pts
              (command "_non" pt) ;; "_non" de tam tat OSNAP, tranh viec diem bi bat lech
            )
            (command "" "" "N")
            
            ;; Xoa Polyline goc
            (entdel ent)
          )
        )
        (setq i (1+ i))
      )
      
      ;; Xoa trang thai hien thi grip (cuc xanh) cua cac doi tuong cu
      (sssetfirst nil nil)
      
      (princ (strcat "\nThanh cong: Da chuyen doi " (itoa (sslength ss)) " Polyline thanh Leader."))
      (setvar "CMDECHO" 1)
    )
    (princ "\nKhong co Polyline nao hop le duoc chon.")
  )
  (princ)
)