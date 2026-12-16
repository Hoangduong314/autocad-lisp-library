;;======================================================================;;
;;  File Name : MatchBlock.lsp                                          ;;
;;  Chức năng : Match / Replace Block trong AutoCAD                     ;;
;;              - Thay thế hàng loạt các block được chọn bằng 1 block   ;;
;;                mẫu được chọn sau                                     ;;
;;              - Giữ nguyên vị trí chèn (Insertion Point) của từng     ;;
;;                block cũ                                              ;;
;;              - Tùy chọn giữ nguyên Góc xoay (Rotation), Tỷ lệ (Scale);;
;;                và Layer của block cũ hoặc lấy theo block mẫu         ;;
;;              - Tự động đồng bộ thuộc tính Attributes (giữ lại text   ;;
;;                của các Tag trùng nhau)                               ;;
;;              - Đồng bộ thông số Dynamic Block từ block mẫu           ;;
;;              - Bỏ qua các block nằm trên Layer bị khóa (Locked)      ;;
;;              - Hỗ trợ Undo 1 bước duy nhất (Ctrl + Z)                ;;
;;                                                                      ;;
;;  Lệnh gọi  :                                                         ;;
;;    - MB        : Match Block (chính)                                 ;;
;;    - RPB       : Replace Block                                       ;;
;;    - MATCHBLOCK: Lệnh đầy đủ                                         ;;
;;======================================================================;;

(vl-load-com)

;; Biến cấu hình toàn cục (mặc định: Giữ nguyên thuộc tính của từng block cũ)
(if (null *MB_KeepRot*)   (setq *MB_KeepRot*   t)) ; t: Giữ góc xoay cũ; nil: Theo block mẫu
(if (null *MB_KeepScale*) (setq *MB_KeepScale* t)) ; t: Giữ scale cũ;    nil: Theo block mẫu
(if (null *MB_KeepLayer*) (setq *MB_KeepLayer* t)) ; t: Giữ layer cũ;    nil: Theo block mẫu
(if (null *MB_CopyDyn*)   (setq *MB_CopyDyn*   t)) ; t: Copy Dynamic properties từ block mẫu

;;----------------------------------------------------------------------;;
;; Cài đặt tùy chọn Match Block (Settings)                              ;;
;;----------------------------------------------------------------------;;
(defun MB:ConfigureSettings (/ ans)
  (princ "\n--- THIET LAP MATCH BLOCK ---")
  
  ;; 1. Góc xoay
  (initget "G M")
  (setq ans (getkword (strcat "\nGoc xoay [Giu cu (G) / Theo mau (M)] <" (if *MB_KeepRot* "G" "M") ">: ")))
  (if (= ans "G") (setq *MB_KeepRot* t))
  (if (= ans "M") (setq *MB_KeepRot* nil))

  ;; 2. Tỷ lệ Scale
  (initget "G M")
  (setq ans (getkword (strcat "\nTy le Scale [Giu cu (G) / Theo mau (M)] <" (if *MB_KeepScale* "G" "M") ">: ")))
  (if (= ans "G") (setq *MB_KeepScale* t))
  (if (= ans "M") (setq *MB_KeepScale* nil))

  ;; 3. Layer
  (initget "G M")
  (setq ans (getkword (strcat "\nLayer [Giu cu (G) / Theo mau (M)] <" (if *MB_KeepLayer* "G" "M") ">: ")))
  (if (= ans "G") (setq *MB_KeepLayer* t))
  (if (= ans "M") (setq *MB_KeepLayer* nil))

  ;; 4. Dynamic Properties
  (initget "C K")
  (setq ans (getkword (strcat "\nDong bo Dynamic Props tu block mau [Co (C) / Khong (K)] <" (if *MB_CopyDyn* "C" "K") ">: ")))
  (if (= ans "C") (setq *MB_CopyDyn* t))
  (if (= ans "K") (setq *MB_CopyDyn* nil))

  (princ "\n--- Da luu thiet lap! Tiep tuc thuc hien... ---")
  (princ)
)

;;----------------------------------------------------------------------;;
;; Hàm thực thi chính                                                   ;;
;;----------------------------------------------------------------------;;
(defun MB:Main (/ *error* app doc ss masterEnt masterVla masterEffName sel cand dxf
                   i oldEnt oldVla insPt rot xs ys zs lay norm owner newVla
                   oldAtts masterDyn pair successCnt lockCnt totalCnt)

  (defun *error* (msg)
    (if doc (vla-endundomark doc))
    (if (and msg (not (wcmatch (strcase msg t) "*break,*cancel*,*exit*")))
      (princ (strcat "\n[MB Error] " msg))
    )
    (princ)
  )

  (setq app (vlax-get-acad-object)
        doc (vla-get-activedocument app)
        ss  nil
  )

  ;; 1. Kiểm tra đối tượng đã chọn trước (PickFirst)
  (if (and (cadr (ssgetfirst))
           (> (sslength (cadr (ssgetfirst))) 0))
    (progn
      (setq ss (ssget "_I" '((0 . "INSERT"))))
      (sssetfirst nil nil)
    )
  )

  ;; 2. Nếu chưa chọn trước, yêu cầu người dùng chọn các block cần thay thế
  (if (null ss)
    (progn
      (princ "\n[Match Block] Chon cac block can thay the...")
      (setq ss (ssget '((0 . "INSERT"))))
    )
  )

  (if (or (null ss) (= 0 (sslength ss)))
    (princ "\n[MB] Khong co block nao duoc chon de thay the.")
    (progn
      (setq totalCnt (sslength ss))
      (princ (strcat "\n[MB] Da chon " (itoa totalCnt) " block can thay the."))

      ;; 3. Chọn 1 block mẫu được chọn sau (hỗ trợ phím S để cài đặt)
      (setq masterEnt nil)
      (while (and (null masterEnt)
                  (progn
                    (initget "Settings S caiDat C")
                    (setq sel (entsel "\n[Match Block] Chon 1 block mau [Cai dat (S)]: "))
                  ))
        (cond
          ((or (= sel "Settings") (= sel "S") (= sel "caiDat") (= sel "C"))
           (MB:ConfigureSettings)
          )
          ((listp sel)
           (setq cand (car sel)
                 dxf  (entget cand))
           (if (/= "INSERT" (cdr (assoc 0 dxf)))
             (princ "\n[Loi] Doi tuong duoc chon khong phai la Block! Vui long chon lai.")
             (setq masterEnt cand)
           )
          )
        )
      )

      ;; 4. Tiến hành thay thế hàng loạt
      (if masterEnt
        (progn
          (setq masterVla (vlax-ename->vla-object masterEnt)
                masterEffName (if (vlax-property-available-p masterVla 'effectivename)
                                (vla-get-effectivename masterVla)
                                (vla-get-name masterVla))
          )

          ;; Nếu block mẫu nằm trong tập hợp các block cần thay thế, loại bỏ nó ra
          (ssdel masterEnt ss)

          ;; Thu thập Dynamic Properties từ block mẫu nếu bật tùy chọn
          (setq masterDyn nil)
          (if (and *MB_CopyDyn*
                   (vlax-property-available-p masterVla 'isdynamicblock)
                   (= :vlax-true (vla-get-isdynamicblock masterVla)))
            (setq masterDyn
              (vl-remove-if 'null
                (mapcar
                  '(lambda (p)
                     (if (and (= :vlax-false (vla-get-readonly p))
                              (/= "ORIGIN" (strcase (vla-get-propertyname p))))
                       (cons (strcase (vla-get-propertyname p)) (vla-get-value p))
                     )
                   )
                  (vlax-invoke masterVla 'getdynamicblockproperties)
                )
              )
            )
          )

          (vla-startundomark doc)
          (setq successCnt 0
                lockCnt    0
          )

          (repeat (setq i (sslength ss))
            (setq oldEnt (ssname ss (setq i (1- i)))
                  oldVla (vlax-ename->vla-object oldEnt)
            )

            ;; Kiểm tra nếu layer của block cũ bị khóa (Locked)
            (if (= 4 (logand 4 (cdr (assoc 70 (tblsearch "layer" (vla-get-layer oldVla))))))
              (setq lockCnt (1+ lockCnt))
              (progn
                ;; Lấy các thông số của block cũ / mẫu theo thiết lập
                (setq insPt (vla-get-insertionpoint oldVla)
                      norm  (vla-get-normal oldVla)
                      rot   (if *MB_KeepRot*   (vla-get-rotation oldVla)    (vla-get-rotation masterVla))
                      xs    (if *MB_KeepScale* (vla-get-xscalefactor oldVla) (vla-get-xscalefactor masterVla))
                      ys    (if *MB_KeepScale* (vla-get-yscalefactor oldVla) (vla-get-yscalefactor masterVla))
                      zs    (if *MB_KeepScale* (vla-get-zscalefactor oldVla) (vla-get-zscalefactor masterVla))
                      lay   (if *MB_KeepLayer* (vla-get-layer oldVla)        (vla-get-layer masterVla))
                )

                ;; Thu thập Attributes của block cũ để chuyển tiếp sang block mới
                (setq oldAtts nil)
                (if (= :vlax-true (vla-get-hasattributes oldVla))
                  (setq oldAtts
                    (mapcar
                      '(lambda (a)
                         (cons (strcase (vla-get-tagstring a)) (vla-get-textstring a))
                       )
                      (vlax-invoke oldVla 'getattributes)
                    )
                  )
                )

                ;; Xác định không gian chứa block cũ (ModelSpace hoặc PaperSpace Layout)
                (setq owner (vla-objectidtoobject doc (vla-get-ownerid oldVla)))

                ;; Chèn block mới tại đúng tọa độ chèn của block cũ
                (setq newVla (vla-insertblock owner insPt masterEffName xs ys zs rot))
                (vla-put-normal newVla norm)
                (vla-put-layer newVla lay)

                ;; Gán lại giá trị Attributes cho block mới nếu trùng Tag
                (if (and oldAtts (= :vlax-true (vla-get-hasattributes newVla)))
                  (foreach att (vlax-invoke newVla 'getattributes)
                    (if (setq pair (assoc (strcase (vla-get-tagstring att)) oldAtts))
                      (vl-catch-all-apply 'vla-put-textstring (list att (cdr pair)))
                    )
                  )
                )

                ;; Đồng bộ Dynamic Block Properties
                (if (and masterDyn
                         (vlax-property-available-p newVla 'isdynamicblock)
                         (= :vlax-true (vla-get-isdynamicblock newVla)))
                  (foreach p (vlax-invoke newVla 'getdynamicblockproperties)
                    (if (setq pair (assoc (strcase (vla-get-propertyname p)) masterDyn))
                      (vl-catch-all-apply 'vla-put-value (list p (cdr pair)))
                    )
                  )
                )

                ;; Cập nhật hiển thị và xóa block cũ
                (vla-update newVla)
                (vla-delete oldVla)

                (setq successCnt (1+ successCnt))
              )
            )
          )

          (vla-endundomark doc)

          ;; Báo cáo kết quả
          (princ (strcat "\n[Thanh cong] Da thay the " (itoa successCnt) " block bang block mau \"" masterEffName "\"."))
          (if (> lockCnt 0)
            (princ (strcat " (Bo qua " (itoa lockCnt) " block do nam tren Layer bi khoa)."))
          )
        )
        (princ "\n[MB] Da huy lenh (chua chon block mau).")
      )
    )
  )
  (princ)
)

;;----------------------------------------------------------------------;;
;; Lệnh tắt                                                             ;;
;;----------------------------------------------------------------------;;
(defun c:mb ()
  (MB:Main)
)

(defun c:rpb ()
  (MB:Main)
)

(defun c:matchblock ()
  (MB:Main)
)

(defun c:replaceblock ()
  (MB:Main)
)

;; Thông báo nạp LISP
(princ "\n[Loaded] MatchBlock.lsp da san sang!")
(princ "\n  - Lenh: MB hoac RPB (Match / Replace Block).")
(princ "\n  - Buoc 1: Chon cac block can thay the.")
(princ "\n  - Buoc 2: Chon 1 block mau (hoac go 'S' de tuy chinh Giu goc xoay/Scale/Layer).")
(princ)
