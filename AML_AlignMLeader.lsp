(defun c:AML (/ ss basePt ent i entData landingPt distance)
  (setq ss (ssget '((0 . "MULTILEADER")))) ; Chọn MLeaders

  (if ss
    (progn
      (setq basePt (getpoint "\nChọn điểm làm gốc: ")) ; Chọn điểm bất kỳ

      (setq i 0)
      (while (< i (sslength ss))
        (setq ent (ssname ss i))
        (setq entData (entget ent)) ; Lấy dữ liệu của MLeader

        (setq landingPt (cdr (assoc 11 entData))) ; Lấy tọa độ Landing Point
        (setq distance (abs (- (car landingPt) (car basePt)))) ; Khoảng cách theo X

        (command "MLEADER" "Modify" ent "Landing Distance" distance "") ; Cập nhật Landing Distance
        (setq i (1+ i))
      )

      (princ "\nHoàn thành điều chỉnh Landing Distance.")
    )
    (princ "\nKhông có MLeader nào được chọn.")
  )
  (princ)
)
