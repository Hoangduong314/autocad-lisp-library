;;; ==========================================================================
;;; MTS_MergeTextStyle.lsp
;;; Lenh: MTS (Merge Text Styles)
;;; 
;;; Tinh nang:
;;; - Giao dien truc quan gom 2 hop chon (2 cot):
;;;     + Cot 1 (Trai): Chon Text Style DICH (Target Style - chi chon 1).
;;;     + Cot 2 (Phai): Chon cac Text Style CAN GOP (Source Styles - chon nhieu).
;;; - Tu dong loai bo Style dich khoi danh sach can gop de tranh nham lan.
;;; - Co nut [Chon tat ca] va [Bo chon] danh sach gop rat tien loi.
;;; - Chuyen doi toan bo TEXT, MTEXT, ATTDEF trong Model, Layout va tat ca Block.
;;; - Dong bo thuoc tinh ATTRIBUTE cua cac Block Reference tren ban ve.
;;; - Tuy chon cap nhat ca Dimension Style & MLeader Style.
;;; - Tuy chon tu dong PURGE sach cac Text Style vua gop.
;;; ==========================================================================

(vl-load-com)

(defun c:MTS ( / *error* *doc* *blocks* *styles* oldCmd dclFile f dch ret
                 allStyles targetStyle sourceList selectedSources selectedUpper
                 curIdx count blk entName obj doPurge doDim doMLeader runCmd
                 updateSources makeAllIndexStr i allIdxStr selIdxs )

  ;; Ham thuc thi command an toan (tuong thich moi phien ban AutoCAD)
  (defun runCmd (lst)
    (if command-s
      (apply 'command-s lst)
      (vl-cmdf (car lst) (cadr lst) (caddr lst) (cadddr lst))
    )
  )

  ;; Quan ly loi va Undo
  (defun *error* (msg)
    (if (and dclFile (findfile dclFile)) (vl-file-delete dclFile))
    (if oldCmd (setvar "CMDECHO" oldCmd))
    (if *doc* (vla-EndUndoMark *doc*))
    (if (and msg (not (member msg '("Function cancelled" "quit / exit abort"))))
      (princ (strcat "\n[MTS] Loi: " msg))
    )
    (princ)
  )

  (setq *doc*    (vla-get-ActiveDocument (vlax-get-acad-object))
        *blocks* (vla-get-Blocks *doc*)
        *styles* (vla-get-TextStyles *doc*)
        oldCmd   (getvar "CMDECHO"))
  (setvar "CMDECHO" 0)

  ;; 1. Lay toan bo danh sach Text Style trong ban ve
  (setq allStyles '())
  (setq tblName (tblnext "STYLE" t))
  (while tblName
    (setq allStyles (cons (cdr (assoc 2 tblName)) allStyles))
    (setq tblName (tblnext "STYLE" nil))
  )
  (setq allStyles (acad_strlsort allStyles))

  (if (null allStyles)
    (progn
      (princ "\n[MTS] Khong tim thay Text Style nao trong ban ve!")
      (setvar "CMDECHO" oldCmd)
      (exit)
    )
  )

  (if (<= (length allStyles) 1)
    (progn
      (alert (strcat "Ban ve hien chi co " (itoa (length allStyles)) " Text Style. Khong co style khac de gop!"))
      (setvar "CMDECHO" oldCmd)
      (exit)
    )
  )

  ;; 2. Tao file DCL giao dien 2 hop chon song song
  (setq dclFile (vl-filename-mktemp "mts_two_lists.dcl"))
  (setq f (open dclFile "w"))
  (write-line "mts_dlg : dialog {" f)
  (write-line "  label = \"Merge Text Styles - Gop Text Style\";" f)
  (write-line "  : row {" f)
  ;; Hop 1: Chon Style dich
  (write-line "    : boxed_column {" f)
  (write-line "      label = \"1. Chon Style DICH (Target):\";" f)
  (write-line "      width = 32;" f)
  (write-line "      : list_box {" f)
  (write-line "        key = \"lst_target\";" f)
  (write-line "        height = 14;" f)
  (write-line "        width = 30;" f)
  (write-line "      }" f)
  (write-line "    }" f)
  ;; Hop 2: Chon cac style can gop
  (write-line "    : boxed_column {" f)
  (write-line "      label = \"2. Chon cac Style CAN GOP (Source):\";" f)
  (write-line "      width = 36;" f)
  (write-line "      : list_box {" f)
  (write-line "        key = \"lst_sources\";" f)
  (write-line "        height = 12;" f)
  (write-line "        width = 34;" f)
  (write-line "        multiple_select = true;" f)
  (write-line "      }" f)
  (write-line "      : row {" f)
  (write-line "        : button { key = \"btn_all\";   label = \"Chon tat ca\"; }" f)
  (write-line "        : button { key = \"btn_clear\"; label = \"Bo chon\"; }" f)
  (write-line "      }" f)
  (write-line "    }" f)
  (write-line "  }" f)
  ;; Tuy chon phu
  (write-line "  : boxed_column {" f)
  (write-line "    label = \"Tuy chon bo sung:\";" f)
  (write-line "    : toggle {" f)
  (write-line "      key = \"chk_purge\";" f)
  (write-line "      label = \"Tu dong PURGE cac Style cu sau khi gop\";" f)
  (write-line "      value = \"1\";" f)
  (write-line "    }" f)
  (write-line "    : toggle {" f)
  (write-line "      key = \"chk_dim\";" f)
  (write-line "      label = \"Cap nhat Text Style trong cac DimStyle dang dung style cu\";" f)
  (write-line "      value = \"1\";" f)
  (write-line "    }" f)
  (write-line "    : toggle {" f)
  (write-line "      key = \"chk_mleader\";" f)
  (write-line "      label = \"Cap nhat Text Style trong cac MultiLeaderStyle\";" f)
  (write-line "      value = \"1\";" f)
  (write-line "    }" f)
  (write-line "  }" f)
  (write-line "  spacer_1;" f)
  (write-line "  ok_cancel;" f)
  (write-line "}" f)
  (close f)

  ;; 3. Ham cap nhat danh sach Style can gop khi thay doi Style dich
  (defun updateSources (target / idxStr k)
    (setq sourceList (vl-remove-if '(lambda (x) (= (strcase x) (strcase target))) allStyles))
    (start_list "lst_sources")
    (mapcar 'add_list sourceList)
    (end_list)
    ;; Mac dinh chon tat ca cac source style
    (setq k 0 idxStr "")
    (repeat (length sourceList)
      (setq idxStr (strcat idxStr (itoa k) " "))
      (setq k (1+ k))
    )
    (set_tile "lst_sources" idxStr)
  )

  ;; Ham tao chuoi index chon tat ca
  (defun makeAllIndexStr (len / k res)
    (setq k 0 res "")
    (repeat len
      (setq res (strcat res (itoa k) " "))
      (setq k (1+ k))
    )
    res
  )

  ;; 4. Hien thi hop thoai
  (setq dch (load_dialog dclFile))
  (if (not (new_dialog "mts_dlg" dch))
    (progn
      (if (findfile dclFile) (vl-file-delete dclFile))
      (setvar "CMDECHO" oldCmd)
      (exit)
    )
  )

  ;; Nap danh sach cho hop Style Dich
  (start_list "lst_target")
  (mapcar 'add_list allStyles)
  (end_list)

  ;; Mac dinh chon Text Style hien hanh
  (setq curIdx (vl-position (getvar "TEXTSTYLE") allStyles))
  (if (not curIdx) (setq curIdx 0))
  (set_tile "lst_target" (itoa curIdx))
  (setq targetStyle (nth curIdx allStyles))

  ;; Khoi tao hop Style Can Gop tuong ung
  (updateSources targetStyle)

  ;; Gan hanh dong cho cac Tile
  (action_tile "lst_target"
    "(setq targetStyle (nth (atoi $value) allStyles))
     (updateSources targetStyle)"
  )

  (action_tile "btn_all"
    "(set_tile \"lst_sources\" (makeAllIndexStr (length sourceList)))"
  )

  (action_tile "btn_clear"
    "(set_tile \"lst_sources\" \"\")"
  )

  (action_tile "accept"
    "(progn
       (setq selIdxs (read (strcat \"(\" (get_tile \"lst_sources\") \")\")))
       (if (null selIdxs)
         (alert \"Vui long chon it nhat 1 Text Style can gop o cot ben phai!\")
         (progn
           (setq selectedSources (mapcar '(lambda (idx) (nth idx sourceList)) selIdxs)
                 doPurge         (get_tile \"chk_purge\")
                 doDim           (get_tile \"chk_dim\")
                 doMLeader       (get_tile \"chk_mleader\"))
           (done_dialog 1)
         )
       )
     )"
  )

  (action_tile "cancel" "(done_dialog 0)")

  (setq ret (start_dialog))
  (unload_dialog dch)
  (if (findfile dclFile) (vl-file-delete dclFile))

  ;; Neu Cancel thi dung
  (if (/= ret 1)
    (progn
      (princ "\n>> Da huy lenh Merge Text Style.")
      (setvar "CMDECHO" oldCmd)
      (princ)
      (exit)
    )
  )

  ;; Chuyen danh sach style can gop sang chu in hoa de so sanh
  (setq selectedUpper (mapcar 'strcase selectedSources))

  ;; 5. Tien hanh gop Text Style
  (vla-StartUndoMark *doc*)
  (princ (strcat "\n>> Dang gop " (itoa (length selectedSources)) " styles vao [" targetStyle "]..."))
  (setq count 0)

  ;; A. Quet ModelSpace, PaperSpace va Block Definitions
  (vlax-for blk *blocks*
    (if (= (vla-get-IsXRef blk) :vlax-false)
      (vlax-for obj blk
        (setq entName (vla-get-ObjectName obj))
        (cond
          ((member entName '("AcDbText" "AcDbMText" "AcDbAttributeDefinition"))
           (if (member (strcase (vla-get-StyleName obj)) selectedUpper)
             (progn
               (vl-catch-all-apply 'vla-put-StyleName (list obj targetStyle))
               (setq count (1+ count))
             )
           )
          )
        )
      )
    )
  )

  ;; B. Dong bo Attribute cua tat ca cac Block Reference tren ban ve
  (vlax-for blk *blocks*
    (if (and (= (vla-get-IsLayout blk) :vlax-true) (= (vla-get-IsXRef blk) :vlax-false))
      (vlax-for obj blk
        (if (and (= (vla-get-ObjectName obj) "AcDbBlockReference")
                 (= (vla-get-HasAttributes obj) :vlax-true))
          (foreach att (vlax-invoke obj 'GetAttributes)
            (if (member (strcase (vla-get-StyleName att)) selectedUpper)
              (progn
                (vl-catch-all-apply 'vla-put-StyleName (list att targetStyle))
                (setq count (1+ count))
              )
            )
          )
        )
      )
    )
  )

  ;; C. Cap nhat cac DimStyle dang tham chieu toi Style can gop
  (if (= doDim "1")
    (vlax-for dimsty (vla-get-DimStyles *doc*)
      (vl-catch-all-apply
        '(lambda ( / dStyName )
           (setq dStyName (vla-get-Name (vla-get-TextStyle dimsty)))
           (if (member (strcase dStyName) selectedUpper)
             (vla-put-TextStyle dimsty (vla-item *styles* targetStyle))
           )
         )
      )
    )
  )

  ;; D. Cap nhat cac MultiLeaderStyle dang tham chieu toi Style can gop
  (if (= doMLeader "1")
    (vl-catch-all-apply
      '(lambda ( / dict entry styObjId targetObjId )
         (setq dict (dictsearch (namedobjdict) "ACAD_MLEADERSTYLE"))
         (if dict
           (progn
             (setq targetObjId (tblobjname "STYLE" targetStyle))
             (foreach item dict
               (if (= (car item) 350)
                 (vl-catch-all-apply
                   '(lambda ( / mldObj ed oldStyEnt oldStyName )
                      (setq mldObj (cdr item))
                      (setq ed (entget mldObj))
                      (if (assoc 340 ed)
                        (progn
                          (setq oldStyEnt (cdr (assoc 340 ed)))
                          (if oldStyEnt
                            (progn
                              (setq oldStyName (cdr (assoc 2 (entget oldStyEnt))))
                              (if (member (strcase oldStyName) selectedUpper)
                                (progn
                                  (setq ed (subst (cons 340 targetObjId) (assoc 340 ed) ed))
                                  (entmod ed)
                                )
                              )
                            )
                          )
                        )
                      )
                    )
                 )
               )
             )
           )
         )
       )
    )
  )

  ;; E. Purge cac Text Style vua gop
  (if (= doPurge "1")
    (progn
      (princ "\n>> Dang Purge cac Text Style vua gop...")
      (foreach s selectedSources
        (runCmd (list "._-PURGE" "_ST" s "_N"))
      )
    )
  )

  ;; 6. Hoan tat
  (vla-EndUndoMark *doc*)
  (vla-Regen *doc* acAllViewports)
  (setvar "CMDECHO" oldCmd)

  (princ "\n========================================================")
  (princ (strcat "\n>> HOAN TAT: Da gop " (itoa count) " doi tuong ve Text Style: [" targetStyle "]."))
  (princ (strcat "\n>> Cac style da gop: " (vl-string-trim " ," (apply 'strcat (mapcar '(lambda (x) (strcat x ", ")) selectedSources)))))
  (if (= doPurge "1") (princ "\n>> Da chay Purge cac Text Style da chon."))
  (princ "\n========================================================\n")
  (princ)
)

(princ "\n>> Da cap nhat MTS_MergeTextStyle.lsp! Go lenh [ MTS ] de su dung.")
(princ)
