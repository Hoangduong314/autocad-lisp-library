(defun c:DelHiddenLayers ( / lay name layList)
  (setq layList nil)
  ;; 1. Quét và lọc danh sách layer
  (while (setq lay (tblnext "LAYER" (not lay)))
    (setq name (cdr (assoc 2 lay)))
    ;; Kiểm tra trạng thái OFF (group 62 âm) hoặc FROZEN (group 70 bit 1)
    (if (or (minusp (cdr (assoc 62 lay)))
            (= (logand (cdr (assoc 70 lay)) 1) 1))
      ;; Bỏ qua layer 0, Defpoints, layer hiện hành và layer của XREF (có dấu |)
      (if (and (/= name "0")
               (/= (strcase name) "DEFPOINTS")
               (/= name (getvar "CLAYER"))
               (not (vl-string-search "|" name)))
        (setq layList (cons name layList))
      )
    )
  )

  ;; 2. Xử lý xóa qua vòng lặp an toàn
  (if layList
    (progn
      (command "_-LAYDEL")
      (foreach n layList
        (command "_Name" n)
      )
      ;; Dấu "" tương đương phím Enter để kết thúc chọn name, "Y" để xác nhận cảnh báo
      (command "" "_Yes") 
      (princ (strcat "\n[Success] Deleted " (itoa (length layList)) " hidden layers."))
    )
    (princ "\n[Info] No valid hidden layers found to delete.")
  )
  (princ)
)