(defun C:AllToByLayer (/ ss)
  (vl-load-com)
  (setq ss (ssget "_A")) ; Chọn tất cả đối tượng trong bản vẽ
  (if ss
    (progn
      (command "_.CHANGE" ss "" "_P" "_C" "ByLayer" "")
      (princ "\nĐã chuyển màu của tất cả đối tượng về ByLayer!")
    )
    (princ "\nKhông có đối tượng nào trong bản vẽ!")
  )
  (princ)
)