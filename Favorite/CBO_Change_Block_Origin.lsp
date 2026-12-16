;;======================================================================;;
;;  CBO: CHANGE BLOCK ORIGIN (RETAIN REFERENCE POSITION)                ;;
;;======================================================================;;
;;  Lisp thay doi toa do diem goc (Origin) cua Block nhung              ;;
;;  GIU NGUYEN 100% VI TRI CUA TAT CA CAC DOI TUONG TRONG BLOCK.        ;;
;;  - Block thuong: doi goc toa do bang cach di chuyen entity va bu     ;;
;;    toa do chen cho tat ca Block References.                          ;;
;;  - Dynamic Block: dat/doi Basepoint Parameter trong BEDIT (khong     ;;
;;    di chuyen hinh hoc hay Parameter/Action, giu nguyen vi tri block).;;
;;                                                                      ;;
;;  Lenh su dung:                                                       ;;
;;    CBO : Thay doi diem goc (Origin) va giu nguyen vi tri block       ;;
;;======================================================================;;

(vl-load-com)

;; Lenh chinh: CBO (Giu nguyen vi tri block tren ban ve)
(defun c:cbo ( / *error* blk bln bpobj cmd count ent frz inbedit isdyn lck mat nbp obj okdyn oldbp ref refs vec vlaent )

    (defun *error* ( msg )
        (if (and inbedit (= 1 (getvar 'blockeditor)) (boundp 'command-s))
            (command-s "_.bclose" "_D")
        )
        (foreach lay frz (vl-catch-all-apply 'vla-put-freeze (list lay :vlax-true)))
        (foreach lay lck (vl-catch-all-apply 'vla-put-lock (list lay :vlax-true)))
        (if (= 'int (type cmd)) (setvar 'cmdecho cmd))
        (LM:endundo (LM:acdoc))
        (if (not (wcmatch (strcase msg t) "*break,*cancel*,*exit*"))
            (princ (strcat "\n[CBO] Loi: " msg))
        )
        (princ)
    )

    (defun CBO:findbp ( / res )
        (vlax-for obj (vla-get-modelspace (LM:acdoc))
            (if (and (not res)
                     (wcmatch (strcase (vla-get-objectname obj)) "*BASEPOINT*")
                )
                (setq res obj)
            )
        )
        res
    )

    (princ "\n--- Lisp CBO: Thay doi Origin Block (giu nguyen vi tri doi tuong) ---")

    (cond
        (   (= 1 (getvar 'blockeditor))
            (princ "\n[CBO] Vui long dong Block Editor (BCLOSE) truoc khi chay lenh CBO.")
        )
        (   (and (getvar 'refeditname) (/= "" (getvar 'refeditname)))
            (princ "\n[CBO] Ban dang o che do Edit In-Place (REFEDIT). Vui long dong REFEDIT (REFCLOSE) truoc khi chay CBO.")
        )
        (   t

    (while
        (progn
            (setvar 'errno 0)
            (setq ent (car (entsel "\nChon Block can doi diem goc (Origin): ")))
            (cond
                (   (= 7 (getvar 'errno))
                    (princ "\nChua chon dung doi tuong, vui long click chon lai.")
                )
                (   (= 'ename (type ent))
                    (if (/= "INSERT" (cdr (assoc 0 (entget ent))))
                        (princ "\nDoi tuong duoc chon khong phai la Block. Vui long chon Block!")
                    )
                )
            )
        )
    )

    (if (and (= 'ename (type ent))
             (= "INSERT" (cdr (assoc 0 (entget ent))))
             (setq vlaent (vlax-ename->vla-object ent))
             (setq bln (LM:blockname vlaent))
        )
        (if (= :vlax-true (vla-get-isxref (vla-item (vla-get-blocks (LM:acdoc)) bln)))
            (princ "\n[CBO] Khong the doi Origin cho Xref.")
            (if (setq nbp (getpoint "\nChon vi tri diem goc MOI (New Origin): "))
                (progn
                    (setq mat   (car (revrefgeom ent))
                          vec   (mxv mat (mapcar '- (trans nbp 1 0) (trans (cdr (assoc 10 (entget ent))) ent 0)))
                          isdyn (and (vlax-property-available-p vlaent 'isdynamicblock)
                                     (= :vlax-true (vla-get-isdynamicblock vlaent)))
                          count 0
                    )
                    (LM:startundo (LM:acdoc))

                    ;; Mo khoa tam thoi cac layer bi khoa
                    (vlax-for lay (vla-get-layers (LM:acdoc))
                        (if (= :vlax-true (vla-get-lock lay))
                            (progn
                                (vla-put-lock lay :vlax-false)
                                (setq lck (cons lay lck))
                            )
                        )
                        (if (and isdyn (= :vlax-true (vla-get-freeze lay)))
                            (if (not (vl-catch-all-error-p (vl-catch-all-apply 'vla-put-freeze (list lay :vlax-false))))
                                (setq frz (cons lay frz))
                            )
                        )
                    )

                    (if isdyn
                        ;; Dynamic Block: them/doi Basepoint Parameter trong BEDIT, KHONG di chuyen refs tren ban ve
                        (progn
                            (setq cmd     (getvar 'cmdecho)
                                  inbedit t
                            )
                            (setvar 'cmdecho 0)
                            (vl-cmdf "_.bedit" bln)
                            (if (= 1 (getvar 'blockeditor))
                                (progn
                                    (if (setq bpobj (CBO:findbp))
                                        (progn
                                            (setq oldbp (cdr (assoc 10 (entget (vlax-vla-object->ename bpobj)))))
                                            (vlax-invoke bpobj 'move oldbp vec)
                                        )
                                        (progn
                                            (vl-cmdf "_.bparameter" "_B" "_non" vec)
                                            (while (> (getvar 'cmdactive) 0) (vl-cmdf))
                                        )
                                    )
                                    (setq okdyn (not (null (CBO:findbp))))
                                    (vl-cmdf "_.bsave")
                                    (vl-cmdf "_.bclose")
                                )
                                (princ (strcat "\n[CBO] Khong mo duoc Block Editor cho [" bln "]."))
                            )
                            (setq inbedit nil)
                            (setvar 'cmdecho cmd)
                            (setq cmd nil)
                        )
                        ;; Block thuong: di chuyen entity trong Block Definition va bu toa do cho tat ca refs
                        (progn
                            (vlax-for obj (vla-item (vla-get-blocks (LM:acdoc)) bln)
                                (if (vlax-write-enabled-p obj)
                                    (vlax-invoke obj 'move vec '(0.0 0.0 0.0))
                                )
                            )
                            (vlax-for blk (vla-get-blocks (LM:acdoc))
                                (if (= :vlax-false (vla-get-isxref blk))
                                    (vlax-for obj blk
                                        (if
                                            (and
                                                (= "AcDbBlockReference" (vla-get-objectname obj))
                                                (= bln (LM:blockname obj))
                                                (vlax-write-enabled-p obj)
                                            )
                                            (setq refs (cons obj refs))
                                        )
                                    )
                                )
                            )
                            (foreach ref refs
                                (vlax-invoke ref 'move '(0.0 0.0 0.0) (mxv (car (refgeom (vlax-vla-object->ename ref))) vec))
                                (setq count (1+ count))
                            )
                            (if (and (entget ent) (= 1 (cdr (assoc 66 (entget ent)))))
                                (progn
                                    (princ "\nDang dong bo lai thuoc tinh Attribute (ATTSYNC)...")
                                    (setq cmd (getvar 'cmdecho))
                                    (setvar 'cmdecho 0)
                                    (vl-cmdf "_.attsync" "_N" bln)
                                    (setvar 'cmdecho cmd)
                                    (setq cmd nil)
                                )
                            )
                        )
                    )

                    ;; Khoi phuc lai trang thai layer ban dau
                    (foreach lay frz (vl-catch-all-apply 'vla-put-freeze (list lay :vlax-true)))
                    (foreach lay lck (vl-catch-all-apply 'vla-put-lock (list lay :vlax-true)))

                    ;; Regen man hinh
                    (vla-regen (LM:acdoc) acallviewports)
                    (LM:endundo (LM:acdoc))

                    (if isdyn
                        (if okdyn
                            (princ (strcat "\n==> Da dat Basepoint Parameter cho Dynamic Block [" bln "]! Cac block cu giu nguyen vi tri; block chen moi se bam vao Basepoint moi."))
                            (princ (strcat "\n[CBO] Khong the tao Basepoint Parameter cho Dynamic Block [" bln "] bang lenh BPARAMETER."))
                        )
                        (princ (strcat "\n==> Da doi Origin cua Block [" bln "] thanh cong! Tat ca " (itoa count) " block van giu nguyen vi tri."))
                    )
                )
            )
        )
    )
        )
    )
    (princ)
)

;;----------------------------------------------------------------------;;
;; Transformation Matrices (gile & Lee Mac)                             ;;
;;----------------------------------------------------------------------;;
(defun refgeom ( ent / ang enx mat ocs )
    (setq enx (entget ent)
          ang (cdr (assoc 050 enx))
          ocs (cdr (assoc 210 enx))
    )
    (list
        (setq mat
            (mxm
                (mapcar '(lambda ( v ) (trans v 0 ocs t))
                   '(
                        (1.0 0.0 0.0)
                        (0.0 1.0 0.0)
                        (0.0 0.0 1.0)
                    )
                )
                (mxm
                    (list
                        (list (cos ang) (- (sin ang)) 0.0)
                        (list (sin ang) (cos ang)     0.0)
                       '(0.0 0.0 1.0)
                    )
                    (list
                        (list (cdr (assoc 41 enx)) 0.0 0.0)
                        (list 0.0 (cdr (assoc 42 enx)) 0.0)
                        (list 0.0 0.0 (cdr (assoc 43 enx)))
                    )
                )
            )
        )
        (mapcar '- (trans (cdr (assoc 10 enx)) ocs 0)
            (mxv mat (cdr (assoc 10 (tblsearch "block" (cdr (assoc 2 enx))))))
        )
    )
)

(defun revrefgeom ( ent / ang enx mat ocs )
    (setq enx (entget ent)
          ang (cdr (assoc 050 enx))
          ocs (cdr (assoc 210 enx))
    )
    (list
        (setq mat
            (mxm
                (list
                    (list (/ 1.0 (cdr (assoc 41 enx))) 0.0 0.0)
                    (list 0.0 (/ 1.0 (cdr (assoc 42 enx))) 0.0)
                    (list 0.0 0.0 (/ 1.0 (cdr (assoc 43 enx))))
                )
                (mxm
                    (list
                        (list (cos ang)     (sin ang) 0.0)
                        (list (- (sin ang)) (cos ang) 0.0)
                       '(0.0 0.0 1.0)
                    )
                    (mapcar '(lambda ( v ) (trans v ocs 0 t))
                        '(
                             (1.0 0.0 0.0)
                             (0.0 1.0 0.0)
                             (0.0 0.0 1.0)
                         )
                    )
                )
            )
        )
        (mapcar '- (cdr (assoc 10 (tblsearch "block" (cdr (assoc 2 enx)))))
            (mxv mat (trans (cdr (assoc 10 enx)) ocs 0))
        )
    )
)

(defun mxv ( m v )
    (mapcar '(lambda ( r ) (apply '+ (mapcar '* r v))) m)
)

(defun mxm ( m n )
    ((lambda ( a ) (mapcar '(lambda ( r ) (mxv a r)) m)) (trp n))
)

(defun trp ( m )
    (apply 'mapcar (cons 'list m))
)

(defun LM:blockname ( obj )
    (if (vlax-property-available-p obj 'effectivename)
        (defun LM:blockname ( obj ) (vla-get-effectivename obj))
        (defun LM:blockname ( obj ) (vla-get-name obj))
    )
    (LM:blockname obj)
)

(defun LM:startundo ( doc )
    (LM:endundo doc)
    (vla-startundomark doc)
)

(defun LM:endundo ( doc )
    (while (= 8 (logand 8 (getvar 'undoctl)))
        (vla-endundomark doc)
    )
)

(defun LM:acdoc nil
    (eval (list 'defun 'LM:acdoc 'nil (vla-get-activedocument (vlax-get-acad-object))))
    (LM:acdoc)
)

;; Thong bao khi load file
(princ "\n================================================================")
(princ "\n[CBO] DA TAI LISP DOI DIEM GOC BLOCK (CHANGE BLOCK ORIGIN)")
(princ "\n  -> Go lenh: CBO : Doi Origin va GIU NGUYEN VI TRI tat ca doi tuong")
(princ "\n================================================================")
(princ)
