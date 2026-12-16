;;======================================================================;;
;;  RSC: RESET BLOCK SCALE TO 1 (KEEP VISUAL DIMENSIONS)                ;;
;;======================================================================;;
;;  Lisp dua ty le Scale (X, Y, Z) cua Block duoc chon ve chuan 1.0     ;;
;;  nhung van GIU NGUYEN 100% KICH THUOC & HINH DANG dang co tren ban ve;;
;;  Ho tro ca Scale am (Negative Scale / Block bi Mirror) & Non-uniform ;;
;;                                                                      ;;
;;  Lenh su dung:                                                       ;;
;;    RSC  : Reset Scale ve 1 (Tao block moi chuan - An toan tuyet doi)  ;;
;;    RSCO : Reset Scale ve 1 & Ghi de truc tiep vao Block goc          ;;
;;======================================================================;;

(vl-load-com)

;;----------------------------------------------------------------------;;
;; Lenh chinh: RSC (Tao Block moi chuan scale 1 de an toan tuyet doi)   ;;
;;----------------------------------------------------------------------;;
(defun c:rsc ( / ss )
  (princ "\n--- RSC: Reset Scale cua Block ve 1 (Giu nguyen kich thuoc tren ban ve) ---")
  (setq ss (ssget '((0 . "INSERT"))))
  (if ss
    (LM:ResetBlockScaleEngine ss nil)
    (princ "\nKhong co Block nao duoc chon.")
  )
  (princ)
)

;;----------------------------------------------------------------------;;
;; Lenh phu: RSCO (Ghi de truc tiep vao Block Definition goc)           ;;
;;----------------------------------------------------------------------;;
(defun c:rsco ( / ss )
  (princ "\n--- RSCO: Reset Scale ve 1 & GHI DE vao Block Definition goc ---")
  (setq ss (ssget '((0 . "INSERT"))))
  (if ss
    (progn
      (initget "Yes No")
      (if (= "Yes" (cond ((getkword "\nCanh bao: Ghi de se thay doi toan bo cac block cung ten trong ban ve. Tiep tuc? [Yes/No] <Yes>: ")) ("Yes")))
        (LM:ResetBlockScaleEngine ss t)
        (princ "\nDa huy thao tac.")
      )
    )
    (princ "\nKhong co Block nao duoc chon.")
  )
  (princ)
)

;;----------------------------------------------------------------------;;
;; Engine xu ly Reset Scale                                             ;;
;; ss       : Selection set cac INSERT                                  ;;
;; overwrite: T = Ghi de block goc | nil = Tao block moi S1             ;;
;;----------------------------------------------------------------------;;
(defun LM:ResetBlockScaleEngine ( ss overwrite / *error* doc ms blks layers lck cnt
                                                skipCount i ent obj bln sx sy sz
                                                newBln attrList att tag newBlkDef
                                                tempIns expObjs safelist idx o newObjs )

  (defun *error* ( msg )
    (foreach lay lck (vl-catch-all-apply 'vla-put-lock (list lay :vlax-true)))
    (if (= 'ename (type tempIns)) (vl-catch-all-apply 'vla-delete (list (vlax-ename->vla-object tempIns))))
    (LM:endundo doc)
    (if (not (wcmatch (strcase msg t) "*break,*cancel*,*exit*"))
      (princ (strcat "\n[RSC] Loi: " msg))
    )
    (princ)
  )

  (setq doc    (vla-get-activedocument (vlax-get-acad-object))
        ms     (vla-get-modelspace doc)
        blks   (vla-get-blocks doc)
        layers (vla-get-layers doc)
        cnt    0
        skipCount 0
        lck    nil
  )

  (LM:startundo doc)

  ;; Mo khoa tam thoi cac layer bi khoa de tranh loi khi sua doi tuong
  (vlax-for lay layers
    (if (= :vlax-true (vla-get-lock lay))
      (progn
        (vla-put-lock lay :vlax-false)
        (setq lck (cons lay lck))
      )
    )
  )

  (setq i (sslength ss))
  (while (> i 0)
    (setq i (1- i)
          ent (ssname ss i)
          obj (vlax-ename->vla-object ent)
    )
    (if (and (= "AcDbBlockReference" (vla-get-objectname obj))
             (vlax-write-enabled-p obj))
      (progn
        (setq sx (vla-get-xscalefactor obj)
              sy (vla-get-yscalefactor obj)
              sz (vla-get-zscalefactor obj)
              bln (LM:blockname obj)
        )

        ;; Kiem tra xem block da co scale chuan 1 chua (X=1, Y=1, Z=1)
        (if (and (< (abs (- sx 1.0)) 1e-6)
                 (< (abs (- sy 1.0)) 1e-6)
                 (< (abs (- sz 1.0)) 1e-6))
          (setq skipCount (1+ skipCount))
          (progn
            ;; Luu lai toan bo gia tri Attributes hien co cua block reference
            (setq attrList nil)
            (if (= :vlax-true (vla-get-hasattributes obj))
              (foreach att (vlax-invoke obj 'getattributes)
                (setq attrList (cons (cons (vla-get-tagstring att) (vla-get-textstring att)) attrList))
              )
            )

            (if overwrite
              ;; ==============================================================
              ;; CHE DO GHI DE (OVERWRITE DEFINITION GOC)
              ;; ==============================================================
              (progn
                ;; Tao cac entity da scale chuan qua Explode block ao
                (setq tempIns (vla-insertblock ms (vlax-3d-point '(0.0 0.0 0.0)) bln sx sy sz 0.0))
                (setq expObjs (vlax-invoke tempIns 'explode))
                (vla-delete tempIns)

                ;; Xoa cac entity cu ben trong Block Definition goc
                (vlax-for sub (vla-item blks bln)
                  (vl-catch-all-apply 'vla-delete (list sub))
                )

                ;; Copy cac entity moi da scale vao Block Definition goc
                (if expObjs
                  (progn
                    (setq safelist (vlax-make-safearray vlax-vbObject (cons 0 (1- (length expObjs)))))
                    (setq idx 0)
                    (foreach o expObjs
                      (vlax-safearray-put-element safelist idx o)
                      (setq idx (1+ idx))
                    )
                    (vla-copyobjects doc safelist (vla-item blks bln))
                    ;; Xoa cac entity tam trong ModelSpace
                    (foreach o expObjs (vl-catch-all-apply 'vla-delete (list o)))
                  )
                )

                ;; Dong bo lai tat ca block reference cua block nay tren ban ve
                (vlax-for blk blks
                  (if (= :vlax-false (vla-get-isxref blk))
                    (vlax-for ref blk
                      (if (and (= "AcDbBlockReference" (vla-get-objectname ref))
                               (= bln (LM:blockname ref)))
                        (progn
                          (vla-put-xscalefactor ref 1.0)
                          (vla-put-yscalefactor ref 1.0)
                          (vla-put-zscalefactor ref 1.0)
                        )
                      )
                    )
                  )
                )
                (vl-cmdf "_.attsync" "_N" bln)
                (setq cnt (1+ cnt))
              )

              ;; ==============================================================
              ;; CHE DO TAO BLOCK MOI (AN TOAN TUYET DOI - MAC DINH)
              ;; ==============================================================
              (progn
                ;; Tao ten block moi theo ten goc va ty le scale (vd: TenGoc_S1...)
                (setq newBln (LM:MakeSafeBlockName blks bln sx sy sz))

                ;; Neu block definition moi chua co trong database thi tao moi
                (if (not (tblsearch "block" newBln))
                  (progn
                    ;; 1. Tao Block Table Record moi voi base point tai (0,0,0)
                    (setq newBlkDef (vla-add blks (vlax-3d-point '(0.0 0.0 0.0)) newBln))

                    ;; 2. Chen block goc tai (0,0,0) voi ti le sx, sy, sz chinh xac (ke ca am)
                    (setq tempIns (vla-insertblock ms (vlax-3d-point '(0.0 0.0 0.0)) bln sx sy sz 0.0))

                    ;; 3. Explode block tam: AutoCAD tu dong scale & mirror toan bo hinh hoc hoan hao
                    (setq expObjs (vlax-invoke tempIns 'explode))
                    (vla-delete tempIns)

                    ;; 4. Chuyen toan bo cac doi tuong da explode vao newBlkDef
                    (if expObjs
                      (progn
                        (setq safelist (vlax-make-safearray vlax-vbObject (cons 0 (1- (length expObjs)))))
                        (setq idx 0)
                        (foreach o expObjs
                          (vlax-safearray-put-element safelist idx o)
                          (setq idx (1+ idx))
                        )
                        (vla-copyobjects doc safelist newBlkDef)
                        ;; Xoa cac doi tuong tam tren ModelSpace
                        (foreach o expObjs (vl-catch-all-apply 'vla-delete (list o)))
                      )
                    )
                  )
                )

                ;; 5. Gan Block Reference duoc chon sang Block Definition moi
                (vla-put-name obj newBln)
                (vla-put-xscalefactor obj 1.0)
                (vla-put-yscalefactor obj 1.0)
                (vla-put-zscalefactor obj 1.0)

                ;; 6. Dong bo va giu nguyen gia tri Attributes neu co
                (if attrList
                  (progn
                    (vl-cmdf "_.attsync" "_N" newBln)
                    (foreach att (vlax-invoke obj 'getattributes)
                      (setq tag (vla-get-tagstring att))
                      (if (assoc tag attrList)
                        (vla-put-textstring att (cdr (assoc tag attrList)))
                      )
                    )
                  )
                )
                (setq cnt (1+ cnt))
              )
            )
          )
        )
      )
    )
  )

  ;; Khoa lai cac layer ban dau
  (foreach lay lck (vl-catch-all-apply 'vla-put-lock (list lay :vlax-true)))

  ;; Regen toan bo man hinh
  (vla-regen doc acallviewports)
  (LM:endundo doc)

  (princ (strcat "\n==> Da Reset Scale ve 1 cho " (itoa cnt) " Block thanh cong!"))
  (if (> skipCount 0)
    (princ (strcat " (Bo qua " (itoa skipCount) " block da o Scale = 1)."))
  )
  (princ)
)

;;----------------------------------------------------------------------;;
;; Ham tao ten Block moi an toan, khong trung lap                       ;;
;;----------------------------------------------------------------------;;
(defun LM:MakeSafeBlockName ( blks baseName sx sy sz / cleanSx cleanSy suffix name idx )
  ;; Loai bo dau tru va dau cham de tao ten block dep
  (setq cleanSx (vl-string-subst "m" "-" (rtos sx 2 3)))
  (setq cleanSx (vl-string-subst "_" "." cleanSx))
  (setq cleanSy (vl-string-subst "m" "-" (rtos sy 2 3)))
  (setq cleanSy (vl-string-subst "_" "." cleanSy))
  
  (setq suffix (strcat "_S1_" cleanSx "x" cleanSy))
  (setq name (strcat baseName suffix))
  (if (not (tblsearch "block" name))
    name
    (progn
      (setq idx 1)
      (while (tblsearch "block" (strcat name "_" (itoa idx)))
        (setq idx (1+ idx))
      )
      (strcat name "_" (itoa idx))
    )
  )
)

;;----------------------------------------------------------------------;;
;; Ham lay ten that (EffectiveName) cua Block                           ;;
;;----------------------------------------------------------------------;;
(defun LM:blockname ( obj )
  (if (vlax-property-available-p obj 'effectivename)
    (defun LM:blockname ( obj ) (vla-get-effectivename obj))
    (defun LM:blockname ( obj ) (vla-get-name obj))
  )
  (LM:blockname obj)
)

;;----------------------------------------------------------------------;;
;; Quan ly Undo Group                                                   ;;
;;----------------------------------------------------------------------;;
(defun LM:startundo ( doc )
  (LM:endundo doc)
  (vla-startundomark doc)
)

(defun LM:endundo ( doc )
  (while (= 8 (logand 8 (getvar 'undoctl)))
    (vla-endundomark doc)
  )
)

;;----------------------------------------------------------------------;;
;; Thong bao khi tai Lisp                                               ;;
;;----------------------------------------------------------------------;;
(princ "\n================================================================")
(princ "\n[RSC] DA TAI LISP RESET SCALE BLOCK VE 1 (HO TRO SCALE AM & NON-UNIFORM)")
(princ "\n  -> Go lenh: RSC  : Reset scale ve 1 (Tao block moi - An toan)")
(princ "\n  -> Go lenh: RSCO : Reset scale ve 1 & Ghi de block definition goc")
(princ "\n================================================================")
(princ)
