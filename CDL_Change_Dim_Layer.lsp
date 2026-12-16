;;; ==========================================================================
;;; CDL_Change Dim Layer.lsp
;;; Lenh: CDL (Change Dim Layer)
;;; 
;;; Chuc nang:
;;; - Doi toan bo cac doi tuong Dimension (kich thuoc) trong ban ve ve 1 Layer duoc chon.
;;; - Ap dung cho: ModelSpace, PaperSpace (Layout) va tat ca cac Block definitions.
;;; - Loai tru: Khong can thiep vao Xref va cac khoi lien ket tu Xref.
;;; - Giao dien: Hop thoai danh sach Layer truc quan, ho tro nut Pick chon truc tiep
;;;   doi tuong tren man hinh de lay Layer.
;;; - Tu dong xu ly mo khoa tam thoi cac Layer bi Lock de doi Layer khong bi loi.
;;; ==========================================================================

(vl-load-com)

(defun c:CDL ( / *error* *doc* *blocks* *layers* oldCmd dclFile f dch ret
                 layerList curLayer targetLayer curIdx blk entName obj count
                 lockedLayers pickEnt pickObj loopAction makeDcl openDialog )

  ;; Ham quan ly loi va khoi phuc he thong
  (defun *error* (msg)
    (if (and dclFile (findfile dclFile)) (vl-file-delete dclFile))
    ;; Khoi phuc layer bi lock neu bi huy giua chung
    (if lockedLayers
      (foreach lay lockedLayers
        (vl-catch-all-apply 'vla-put-Lock (list lay :vlax-true))
      )
    )
    (if oldCmd (setvar "CMDECHO" oldCmd))
    (if *doc* (vla-EndUndoMark *doc*))
    (if (and msg (not (member msg '("Function cancelled" "quit / exit abort"))))
      (princ (strcat "\n[CDL] Loi: " msg))
    )
    (princ)
  )

  (setq *doc*    (vla-get-ActiveDocument (vlax-get-acad-object))
        *blocks* (vla-get-Blocks *doc*)
        *layers* (vla-get-Layers *doc*)
        oldCmd   (getvar "CMDECHO"))
  (setvar "CMDECHO" 0)

  ;; 1. Lay danh sach toan bo Layer trong ban ve
  (setq layerList '())
  (vlax-for lay *layers*
    (setq layerList (cons (vla-get-Name lay) layerList))
  )
  (setq layerList (acad_strlsort layerList))

  (if (null layerList)
    (progn
      (princ "\n[CDL] Khong tim thay Layer nao trong ban ve!")
      (setvar "CMDECHO" oldCmd)
      (exit)
    )
  )

  ;; 2. Tao file giao dien DCL
  (defun makeDcl ( / f path )
    (setq path (vl-filename-mktemp "cdl_dialog.dcl"))
    (setq f (open path "w"))
    (write-line "cdl_dlg : dialog {" f)
    (write-line "  label = \"CDL - Change Dimension Layer\";" f)
    (write-line "  : boxed_column {" f)
    (write-line (strcat "    label = \"Chon Layer dich cho Dimension (Tong so: " (itoa (length layerList)) " Layers):\";") f)
    (write-line "    : list_box {" f)
    (write-line "      key = \"lst_layers\";" f)
    (write-line "      height = 14;" f)
    (write-line "      width = 38;" f)
    (write-line "      allow_accept = true;" f)
    (write-line "    }" f)
    (write-line "    : button {" f)
    (write-line "      key = \"btn_pick\";" f)
    (write-line "      label = \">> Chon doi tuong tren man hinh de lay Layer <<\";" f)
    (write-line "      alignment = centered;" f)
    (write-line "    }" f)
    (write-line "  }" f)
    (write-line "  : text {" f)
    (write-line "    key = \"lbl_info\";" f)
    (write-line "    label = \"\";" f)
    (write-line "  }" f)
    (write-line "  spacer_1;" f)
    (write-line "  ok_cancel;" f)
    (write-line "}" f)
    (close f)
    path
  )

  (setq dclFile (makeDcl))

  ;; Mac dinh chon Layer hien hanh
  (setq targetLayer (getvar "CLAYER"))
  (if (not (member targetLayer layerList))
    (setq targetLayer (car layerList))
  )

  ;; 3. Vong lap hien thi hop thoai (cho phep Pick doi tuong roi mo lai hop thoai)
  (setq loopAction t)
  (while loopAction
    (setq dch (load_dialog dclFile))
    (if (not (new_dialog "cdl_dlg" dch))
      (progn
        (if (findfile dclFile) (vl-file-delete dclFile))
        (setvar "CMDECHO" oldCmd)
        (exit)
      )
    )

    ;; Nap danh sach vao ListBox
    (start_list "lst_layers")
    (mapcar 'add_list layerList)
    (end_list)

    ;; Focus vao Layer hien tai
    (setq curIdx (vl-position targetLayer layerList))
    (if (not curIdx) (setq curIdx 0))
    (set_tile "lst_layers" (itoa curIdx))
    (set_tile "lbl_info" (strcat "Layer da chon: [" targetLayer "]"))

    ;; Gan action
    (action_tile "lst_layers"
      "(setq targetLayer (nth (atoi $value) layerList))
       (set_tile \"lbl_info\" (strcat \"Layer da chon: [\" targetLayer \"]\"))"
    )

    ;; Nut Pick tren man hinh
    (action_tile "btn_pick" "(done_dialog 2)")

    ;; Nut OK & Cancel
    (action_tile "accept" "(done_dialog 1)")
    (action_tile "cancel" "(done_dialog 0)")

    (setq ret (start_dialog))
    (unload_dialog dch)

    (cond
      ;; Truong hop 1: Nguoi dung bam OK hoac double-click
      ((= ret 1)
       (setq loopAction nil)
      )

      ;; Truong hop 2: Nguoi dung bam nut Pick
      ((= ret 2)
       (setvar "ERRNO" 0)
       (setq pickEnt (entsel "\nChon 1 doi tuong de lay Layer dich: "))
       (if pickEnt
         (progn
           (setq targetLayer (cdr (assoc 8 (entget (car pickEnt)))))
           (princ (strcat "\n>> Da lay Layer: [" targetLayer "]"))
         )
         (princ "\n>> Khong chon doi tuong nao, giu nguyen Layer cu.")
       )
      )

      ;; Truong hop 0: Nguoi dung bam Cancel hoac ESC
      (t
       (setq loopAction nil
             targetLayer nil)
      )
    )
  )

  (if (findfile dclFile) (vl-file-delete dclFile))

  ;; Neu huy lenh
  (if (null targetLayer)
    (progn
      (princ "\n>> Da huy lenh CDL.")
      (setvar "CMDECHO" oldCmd)
      (princ)
      (exit)
    )
  )

  ;; 4. Thuc hien chuyen Layer toan bo Dimension
  (vla-StartUndoMark *doc*)
  (princ (strcat "\n>> Dang chuyen tat ca Dimension ve Layer: [" targetLayer "]..."))

  ;; A. Mo khoa tam thoi cac Layer bi Lock de dam bao doi duoc 100%
  (setq lockedLayers '())
  (vlax-for lay *layers*
    (if (= (vla-get-Lock lay) :vlax-true)
      (progn
        (setq lockedLayers (cons lay lockedLayers))
        (vl-catch-all-apply 'vla-put-Lock (list lay :vlax-false))
      )
    )
  )

  (setq count 0)

  ;; B. Duyet tat ca cac Blocks (ModelSpace, PaperSpace va User Blocks)
  (vlax-for blk *blocks*
    (setq blkName (vla-get-Name blk))
    ;; Loai bo:
    ;; 1. Xref (IsXRef = true)
    ;; 2. Cac khoi phu thuoc tu Xref (ten co chua dau '|')
    ;; 3. Cac khoi tao san noi bo cua Dimension (bat dau bang '*D') de khong lam hong hien thi
    (if (and (= (vla-get-IsXRef blk) :vlax-false)
             (not (wcmatch blkName "*|*"))
             (not (wcmatch (strcase blkName) "`*D*")))
      (vlax-for obj blk
        (setq entName (vla-get-ObjectName obj))
        ;; Kiem tra doi tuong co phai la Dimension
        (if (wcmatch entName "AcDb*Dimension")
          (if (/= (strcase (vla-get-Layer obj)) (strcase targetLayer))
            (progn
              (vl-catch-all-apply 'vla-put-Layer (list obj targetLayer))
              (setq count (1+ count))
            )
          )
        )
      )
    )
  )

  ;; C. Khoi phuc lai trang thai Lock cho cac Layer ban dau
  (if lockedLayers
    (foreach lay lockedLayers
      (vl-catch-all-apply 'vla-put-Lock (list lay :vlax-true))
    )
  )

  ;; 5. Ket thuc & Cap nhat hien thi
  (vla-EndUndoMark *doc*)
  (vla-Regen *doc* acAllViewports)
  (setvar "CMDECHO" oldCmd)

  (princ "\n========================================================")
  (princ (strcat "\n>> HOAN TAT [CDL]: Da chuyen " (itoa count) " doi tuong Dimension ve Layer: [" targetLayer "]."))
  (princ "\n>> Da bao gom cac Dim trong Block thuong, loai tru Xref an toan.")
  (princ "\n========================================================\n")
  (princ)
)

(princ "\n>> Da load CDL_Change Dim Layer.lsp thanh cong! Go lenh [ CDL ] de su dung.")
(princ)
