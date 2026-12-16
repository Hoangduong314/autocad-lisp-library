(defun c:TD2PL ( / data coords pt)
  ;; Lấy dữ liệu từ clipboard
  (vl-load-com)
  (setq data (vlax-get (vlax-get (vlax-create-object "htmlfile") 'parentWindow) 'clipboardData))
  (setq data (vlax-invoke data 'GetData "Text"))

  ;; Chuyển chuỗi thành danh sách số
  ;; Giả sử dữ liệu paste dạng: X Y xuống dòng
  (setq coords (read (strcat "(" data ")")))

  ;; Bắt đầu vẽ polyline
  (command "_.PLINE")
  (while coords
    (setq pt (list (car coords) (cadr coords) 0.0))
    (command pt)
    (setq coords (cddr coords)) ;; bỏ qua 2 phần tử (X,Y) đã dùng
  )
  (command "") ;; kết thúc polyline
  (princ "\nPolyline đã được tạo từ clipboard.")
  (princ)
)
