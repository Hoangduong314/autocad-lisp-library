;;; ==========================================================================
;;; CTS_ChangeTextStyleProps.lsp
;;; Lenh: CTS (Change Text Specs by Style)
;;; 
;;; Chuc nang:
;;; - Doi thong so hang loat cho tat ca cac chu (TEXT, MTEXT, ATTDEF, ATTRIB)
;;;   thuoc cung 1 Text Style duoc chon.
;;; - Ho tro chon Style tu danh sach hoac Pick truc tiep chu tren man hinh.
;;; - Cac thong so tuy chon thay doi doc lap (co tick chon):
;;;     + Width Factor (He so be rong chu: vd 0.8, 1.0, 0.75)
;;;     + Text Height (Chieu cao chu)
;;;     + Oblique Angle (Goc nghieng do)
;;;     + Layer (Chuyen chu cua style do ve 1 layer chi dinh)
;;;     + Cap nhat truc tiep vao dinh nghia Text Style goc (Style Definition)
;;; - Ap dung cho: ModelSpace, PaperSpace (Layout) va tat ca cac Block (tru Xref).
;;; ==========================================================================

(vl-load-com)

(defun c:CTS ( / *error* *doc* *blocks* *styles* *layers* oldCmd dclFile f dch ret
                 styleList layerList selStyle curIdx targetStyle
                 doWidth valWidth doHeight valHeight doOblique valOblique radOblique
                 doLayer valLayer doUpdateDef doBlocks count
                 makeDcl loopAction pickEnt pickObj entName obj blk
                 lockedLayers isMatch )

  ;; Ham quan ly loi va khoi phuc
  (defun *error* (msg)
    (if (and dclFile (findfile dclFile)) (vl-file-delete dclFile))
    (if lockedLayers
      (foreach lay lockedLayers
        (vl-catch-all-apply 'vla-put-Lock (list lay :vlax-true))
      )
    )
    (if oldCmd (setvar "CMDECHO" oldCmd))
    (if *doc* (vla-EndUndoMark *doc*))
    (if (and msg (not (member msg '("Function cancelled" "quit / exit abort"))))
      (princ (strcat "\n[CTS] Loi: " msg))
    )
    (princ)
  )

  (setq *doc*    (vla-get-ActiveDocument (vlax-get-acad-object))
        *blocks* (vla-get-Blocks *doc*)
        *styles* (vla-get-TextStyles *doc*)
        *layers* (vla-get-Layers *doc*)
        oldCmd   (getvar "CMDECHO"))
  (setvar "CMDECHO" 0)

  ;; 1. Lay danh sach Text Styles
  (setq styleList '())
  (setq tblName (tblnext "STYLE" t))
  (while tblName
    (setq styleList (cons (cdr (assoc 2 tblName)) styleList))
    (setq tblName (tblnext "STYLE" nil))
  )
  (setq styleList (acad_strlsort styleList))

  (if (null styleList)
    (progn
      (princ "\n[CTS] Khong tim thay Text Style nao trong ban ve!")
      (setvar "CMDECHO" oldCmd)
      (exit)
    )
  )

  ;; Lay danh sach Layers
  (setq layerList '())
  (vlax-for lay *layers*
    (setq layerList (cons (vla-get-Name lay) layerList))
  )
  (setq layerList (acad_strlsort layerList))

  ;; 2. Tao file DCL giao dien
  (defun makeDcl ( / f path )
    (setq path (vl-filename-mktemp "cts_dialog.dcl"))
    (setq f (open path "w"))
    (write-line "cts_dlg : dialog {" f)
    (write-line "  label = \"CTS - Doi thong so chu theo Text Style\";" f)
    
    ;; Khung chon Text Style
    (write-line "  : boxed_column {" f)
    (write-line "    label = \"1. Chon Text Style can ap dung:\";" f)
    (write-line "    : row {" f)
    (write-line "      : popup_list {" f)
    (write-line "        key = \"pop_style\";" f)
    (write-line "        width = 28;" f)
    (write-line "      }" f)
    (write-line "      : button {" f)
    (write-line "        key = \"btn_pick\";" f)
    (write-line "        label = \">> Pick chu mau <<\";" f)
    (write-line "      }" f)
    (write-line "    }" f)
    (write-line "    : text { key = \"lbl_fontinfo\"; label = \"\"; }" f)
    (write-line "  }" f)

    ;; Khung thong so can doi
    (write-line "  : boxed_column {" f)
    (write-line "    label = \"2. Cac thong so can thay doi hang loat:\";" f)
    
    ;; Width factor
    (write-line "    : row {" f)
    (write-line "      : toggle { key = \"chk_width\"; label = \"Width Factor (He so be rong):\"; value = \"1\"; }" f)
    (write-line "      : edit_box { key = \"edt_width\"; value = \"0.80\"; width = 8; }" f)
    (write-line "    }" f)
    
    ;; Text Height
    (write-line "    : row {" f)
    (write-line "      : toggle { key = \"chk_height\"; label = \"Text Height (Chieu cao chu):\"; value = \"0\"; }" f)
    (write-line "      : edit_box { key = \"edt_height\"; value = \"2.50\"; width = 8; }" f)
    (write-line "    }" f)

    ;; Oblique Angle
    (write-line "    : row {" f)
    (write-line "      : toggle { key = \"chk_oblique\"; label = \"Oblique Angle (Goc nghieng do):\"; value = \"0\"; }" f)
    (write-line "      : edit_box { key = \"edt_oblique\"; value = \"0\"; width = 8; }" f)
    (write-line "    }" f)

    ;; Layer
    (write-line "    : row {" f)
    (write-line "      : toggle { key = \"chk_layer\"; label = \"Doi sang Layer:\"; value = \"0\"; }" f)
    (write-line "      : popup_list { key = \"pop_layer\"; width = 18; }" f)
    (write-line "    }" f)
    (write-line "  }" f)

    ;; Khung pham vi ap dung
    (write-line "  : boxed_column {" f)
    (write-line "    label = \"3. Pham vi ap dung:\";" f)
    (write-line "    : toggle { key = \"chk_def\"; label = \"Cap nhat vao dinh nghia Text Style goc\"; value = \"1\"; }" f)
    (write-line "    : toggle { key = \"chk_blocks\"; label = \"Ap dung ca chu & Attribute trong cac Block (tru Xref)\"; value = \"1\"; }" f)
    (write-line "  }" f)

    (write-line "  spacer_1;" f)
    (write-line "  ok_cancel;" f)
    (write-line "}" f)
    (close f)
    path
  )

  (setq dclFile (makeDcl))

  ;; Mac dinh chon Text Style hien hanh
  (setq selStyle (getvar "TEXTSTYLE"))
  (if (not (member selStyle styleList))
    (setq selStyle (car styleList))
  )

  ;; 3. Vong lap hien thi hop thoai (ho tro Pick text roi quay lai hop thoai)
  (setq loopAction t)
  (while loopAction
    (setq dch (load_dialog dclFile))
    (if (not (new_dialog "cts_dlg" dch))
      (progn
        (if (findfile dclFile) (vl-file-delete dclFile))
        (setvar "CMDECHO" oldCmd)
        (exit)
      )
    )

    ;; Nap danh sach Style
    (start_list "pop_style")
    (mapcar 'add_list styleList)
    (end_list)
    (setq curIdx (vl-position selStyle styleList))
    (if (not curIdx) (setq curIdx 0))
    (set_tile "pop_style" (itoa curIdx))

    ;; Hien thi thong tin Font cua Style
    (setq styData (tblsearch "STYLE" selStyle))
    (set_tile "lbl_fontinfo" (strcat "Font hien tai: " (if styData (cdr (assoc 3 styData)) "Chua ro")))

    ;; Nap danh sach Layer
    (start_list "pop_layer")
    (mapcar 'add_list layerList)
    (end_list)
    (setq curLayIdx (vl-position (getvar "CLAYER") layerList))
    (if (not curLayIdx) (setq curLayIdx 0))
    (set_tile "pop_layer" (itoa curLayIdx))

    ;; Khoi tao bat/tat cho cac o edit box
    (mode_tile "edt_width"   (if (= (get_tile "chk_width") "1") 0 1))
    (mode_tile "edt_height"  (if (= (get_tile "chk_height") "1") 0 1))
    (mode_tile "edt_oblique" (if (= (get_tile "chk_oblique") "1") 0 1))
    (mode_tile "pop_layer"   (if (= (get_tile "chk_layer") "1") 0 1))

    ;; Gan action cho cac toggle
    (action_tile "chk_width"   "(mode_tile \"edt_width\" (if (= $value \"1\") 0 1))")
    (action_tile "chk_height"  "(mode_tile \"edt_height\" (if (= $value \"1\") 0 1))")
    (action_tile "chk_oblique" "(mode_tile \"edt_oblique\" (if (= $value \"1\") 0 1))")
    (action_tile "chk_layer"   "(mode_tile \"pop_layer\" (if (= $value \"1\") 0 1))")

    ;; Khi doi Style tren Popup
    (action_tile "pop_style"
      "(setq selStyle (nth (atoi $value) styleList))
       (setq styData (tblsearch \"STYLE\" selStyle))
       (set_tile \"lbl_fontinfo\" (strcat \"Font hien tai: \" (if styData (cdr (assoc 3 styData)) \"\")))"
    )

    ;; Nut Pick tren man hinh
    (action_tile "btn_pick" "(done_dialog 2)")

    ;; Nut OK
    (action_tile "accept"
      "(progn
         (setq doWidth    (get_tile \"chk_width\")
               valWidth   (atof (get_tile \"edt_width\"))
               doHeight   (get_tile \"chk_height\")
               valHeight  (atof (get_tile \"edt_height\"))
               doOblique  (get_tile \"chk_oblique\")
               valOblique (atof (get_tile \"edt_oblique\"))
               doLayer    (get_tile \"chk_layer\")
               valLayer   (nth (atoi (get_tile \"pop_layer\")) layerList)
               doUpdateDef(get_tile \"chk_def\")
               doBlocks   (get_tile \"chk_blocks\"))
         (cond
           ((and (= doWidth \"1\") (<= valWidth 0.0))
            (alert \"Width Factor phai la so duong (> 0)!\")
           )
           ((and (= doHeight \"1\") (<= valHeight 0.0))
            (alert \"Text Height phai la so duong (> 0)!\")
           )
           (t
            (done_dialog 1)
           )
         )
       )"
    )
    (action_tile "cancel" "(done_dialog 0)")

    (setq ret (start_dialog))
    (unload_dialog dch)

    (cond
      ;; Bam OK
      ((= ret 1)
       (setq loopAction nil)
      )
      ;; Bam Pick
      ((= ret 2)
       (setvar "ERRNO" 0)
       (setq pickEnt (entsel "\nChon 1 chu (Text/MText/Dimension/Block) tren man hinh: "))
       (if pickEnt
         (progn
           (setq pickObj (vlax-ename->vla-object (car pickEnt)))
           (cond
             ((vlax-property-available-p pickObj 'StyleName)
              (setq selStyle (vla-get-StyleName pickObj))
              (princ (strcat "\n>> Da nhan dien Style: [" selStyle "]"))
             )
             ((= (vla-get-ObjectName pickObj) "AcDbBlockReference")
              (setq foundSty nil)
              (if (= (vla-get-HasAttributes pickObj) :vlax-true)
                (foreach att (vlax-invoke pickObj 'GetAttributes)
                  (if (not foundSty) (setq foundSty (vla-get-StyleName att)))
                )
              )
              (if foundSty
                (setq selStyle foundSty)
                (princ "\n>> Block khong co chu attribute.")
              )
             )
             (t
              (setq styCode (cdr (assoc 7 (entget (car pickEnt)))))
              (if styCode (setq selStyle styCode))
             )
           )
         )
         (princ "\n>> Khong pick duoc chu nao.")
       )
      )
      ;; Bam Cancel / ESC
      (t
       (setq loopAction nil
             selStyle nil)
      )
    )
  )

  (if (findfile dclFile) (vl-file-delete dclFile))

  (if (null selStyle)
    (progn
      (princ "\n>> Da huy lenh CTS.")
      (setvar "CMDECHO" oldCmd)
      (princ)
      (exit)
    )
  )

  ;; 4. Tien hanh ap dung thong so
  (vla-StartUndoMark *doc*)
  (princ (strcat "\n>> Dang cap nhat thong so cho Text Style: [" selStyle "]..."))
  (setq count 0)

  (if (= doOblique "1")
    (setq radOblique (* valOblique (/ pi 180.0)))
  )

  ;; A. Mo khoa tam thoi cac Layer bi lock
  (setq lockedLayers '())
  (vlax-for lay *layers*
    (if (= (vla-get-Lock lay) :vlax-true)
      (progn
        (setq lockedLayers (cons lay lockedLayers))
        (vl-catch-all-apply 'vla-put-Lock (list lay :vlax-false))
      )
    )
  )

  ;; B. Cap nhat dinh nghia Text Style goc neu duoc chon
  (if (= doUpdateDef "1")
    (vl-catch-all-apply
      '(lambda ( / styObj )
         (setq styObj (vla-item *styles* selStyle))
         (if (= doWidth "1")
           (vla-put-Width styObj valWidth)
         )
         (if (= doHeight "1")
           (vla-put-Height styObj valHeight)
         )
         (if (= doOblique "1")
           (vla-put-ObliqueAngle styObj radOblique)
         )
         (princ "\n>> Da cap nhat dinh nghia Text Style goc.")
       )
    )
  )

  ;; C. Quet va cap nhat cac doi tuong chu
  (setq targetUpper (strcase selStyle))

  (vlax-for blk *blocks*
    (setq blkName (vla-get-Name blk))
    ;; Kiem tra pham vi: Model, Paper, va User Blocks (neu doBlocks = 1)
    (if (and (= (vla-get-IsXRef blk) :vlax-false)
             (not (wcmatch blkName "*|*"))
             (or (= doBlocks "1") (vla-get-IsLayout blk)))
      (vlax-for obj blk
        (setq entName (vla-get-ObjectName obj))
        (cond
          ;; TEXT va ATTDEF
          ((member entName '("AcDbText" "AcDbAttributeDefinition"))
           (if (= (strcase (vla-get-StyleName obj)) targetUpper)
             (progn
               (if (= doWidth "1")
                 (vl-catch-all-apply 'vla-put-ScaleFactor (list obj valWidth))
               )
               (if (= doHeight "1")
                 (vl-catch-all-apply 'vla-put-Height (list obj valHeight))
               )
               (if (= doOblique "1")
                 (vl-catch-all-apply 'vla-put-ObliqueAngle (list obj radOblique))
               )
               (if (= doLayer "1")
                 (vl-catch-all-apply 'vla-put-Layer (list obj valLayer))
               )
               (setq count (1+ count))
             )
           )
          )

          ;; MTEXT
          ((= entName "AcDbMText")
           (if (= (strcase (vla-get-StyleName obj)) targetUpper)
             (progn
               (if (= doHeight "1")
                 (vl-catch-all-apply 'vla-put-Height (list obj valHeight))
               )
               (if (= doLayer "1")
                 (vl-catch-all-apply 'vla-put-Layer (list obj valLayer))
               )
               (setq count (1+ count))
             )
           )
          )
        )
      )
    )
  )

  ;; D. Dong bo Attribute cua cac Block Reference da chen tren ban ve
  (if (= doBlocks "1")
    (vlax-for blk *blocks*
      (if (and (= (vla-get-IsLayout blk) :vlax-true) (= (vla-get-IsXRef blk) :vlax-false))
        (vlax-for obj blk
          (if (and (= (vla-get-ObjectName obj) "AcDbBlockReference")
                   (= (vla-get-HasAttributes obj) :vlax-true))
            (foreach att (vlax-invoke obj 'GetAttributes)
              (if (= (strcase (vla-get-StyleName att)) targetUpper)
                (progn
                  (if (= doWidth "1")
                    (vl-catch-all-apply 'vla-put-ScaleFactor (list att valWidth))
                  )
                  (if (= doHeight "1")
                    (vl-catch-all-apply 'vla-put-Height (list att valHeight))
                  )
                  (if (= doOblique "1")
                    (vl-catch-all-apply 'vla-put-ObliqueAngle (list att radOblique))
                  )
                  (if (= doLayer "1")
                    (vl-catch-all-apply 'vla-put-Layer (list att valLayer))
                  )
                  (setq count (1+ count))
                )
              )
            )
          )
        )
      )
    )
  )

  ;; E. Khoi phuc Layer lock
  (if lockedLayers
    (foreach lay lockedLayers
      (vl-catch-all-apply 'vla-put-Lock (list lay :vlax-true))
    )
  )

  ;; 5. Ket thuc
  (vla-EndUndoMark *doc*)
  (vla-Regen *doc* acAllViewports)
  (setvar "CMDECHO" oldCmd)

  (princ "\n========================================================")
  (princ (strcat "\n>> HOAN TAT [CTS]: Da cap nhat thong so cho " (itoa count) " chu thuoc Style: [" selStyle "]."))
  (if (= doWidth "1")   (princ (strcat "\n   - Width Factor: " (rtos valWidth 2 2))))
  (if (= doHeight "1")  (princ (strcat "\n   - Text Height: " (rtos valHeight 2 2))))
  (if (= doOblique "1") (princ (strcat "\n   - Oblique Angle: " (rtos valOblique 2 1) " do")))
  (if (= doLayer "1")   (princ (strcat "\n   - Layer: " valLayer)))
  (princ "\n========================================================\n")
  (princ)
)

(princ "\n>> Da load CTS_ChangeTextStyleProps.lsp thanh cong! Go lenh [ CTS ] de su dung.")
(princ)
