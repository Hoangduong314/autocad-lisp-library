;;; ==========================================================================
;;; Lệnh: RTD (Remove Text, Dimension, Leader)
;;; Chức năng: Loại trừ tất cả Dimension, Text (DText, MText, RText, ArcAlignedText),
;;;            Leader (Leader, MLeader), Tolerance ra khỏi các đối tượng đang chọn,
;;;            và giữ các đối tượng còn lại ở trạng thái đang được chọn (Grip/Pickfirst).
;;; ==========================================================================

(defun c:RTD ( / ss i ent etype delCount)
  (vl-load-com)
  
  ;; 1. Lấy tập chọn hiện tại (Pickfirst) hoặc yêu cầu người dùng quét chọn
  (setq ss (ssget "_I"))
  (if (not ss)
    (progn
      (prompt "\nChọn các đối tượng cần lọc (sẽ loại trừ Dim, Text, Leader): ")
      (setq ss (ssget))
    )
  )

  ;; 2. Duyệt và loại bỏ các đối tượng chú thích ra khỏi tập chọn
  (if ss
    (progn
      (setq i (sslength ss)
            delCount 0
      )
      (while (> i 0)
        (setq i (1- i)
              ent (ssname ss i)
              etype (cdr (assoc 0 (entget ent)))
        )
        ;; Kiểm tra nếu đối tượng thuộc nhóm Dimension, Text, Leader, Tolerance
        (if (wcmatch etype "*DIMENSION,TEXT,MTEXT,RTEXT,ARCALIGNEDTEXT,LEADER,MLEADER,MULTILEADER,TOLERANCE")
          (progn
            (ssdel ent ss)
            (setq delCount (1+ delCount))
          )
        )
      )
      
      ;; 3. Cập nhật lại tập chọn (Grip / Pickfirst) trên màn hình
      (sssetfirst nil nil) ; Xóa tập chọn cũ
      (if (> (sslength ss) 0)
        (progn
          (sssetfirst nil ss)
          (princ (strcat "\nĐã loại trừ " (itoa delCount) " đối tượng (Dim/Text/Leader). Còn lại " (itoa (sslength ss)) " đối tượng được chọn."))
        )
        (princ (strcat "\nĐã loại trừ hết " (itoa delCount) " đối tượng. Không còn đối tượng nào được giữ lại."))
      )
    )
    (princ "\nKhông có đối tượng nào được chọn.")
  )
  (princ)
)

(princ "\nĐã tải Lisp! Gõ lệnh RTD để loại trừ Dim, Text, Leader khỏi vùng chọn.")
(princ)
