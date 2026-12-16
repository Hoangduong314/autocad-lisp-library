;;; ==========================================================================
;;; CCL_Change color.lsp
;;; Lenh: CCL (Change Color to RGB) / CHANGECOLOR
;;;
;;; Chuc nang:
;;; - Nhap ma mau ACI (1 - 255), Pick doi tuong mau hoac chon tu Bang mau.
;;; - Tu dong tra ma mau RGB (TrueColor) tuong ung cua AutoCAD cho ma ACI do.
;;; - Chuyen tat ca cac doi tuong trong ban ve dang co mau la ACI do sang
;;;   mau RGB tuong ung.
;;; - Tuy chon xu ly them cac doi tuong dang de ByLayer co Layer mang mau do
;;;   (giu nguyen ByLayer bang cach doi mau Layer, hoac doi truc tiep doi tuong).
;;; - Ap dung cho: ModelSpace, tat ca Layout (PaperSpace), cac Block thuong,
;;;   Dynamic Block va Attribute (ATTRIB) ben trong Block.
;;; - Loai tru an toan: Xref, khoi phu thuoc Xref, khoi noi bo Dim (*D*) va
;;;   Viewport he thong.
;;; - Tu dong mo khoa tam thoi Layer bi Lock va ho tro Undo 1 buoc (Ctrl + Z).
;;; ==========================================================================

(vl-load-com)

;; --------------------------------------------------------------------------
;; Helper: Chuyen doi ma mau ACI (1-255) sang danh sach (R G B)
;; --------------------------------------------------------------------------
(defun CCL:ACI->RGB (aci *acad* *layers* / cmCol r g b lay0)
  (setq cmCol (vl-catch-all-apply
                'vla-GetInterfaceObject
                (list *acad* (strcat "AutoCAD.AcCmColor." (substr (getvar "ACADVER") 1 2)))
              )
  )
  (if (or (vl-catch-all-error-p cmCol) (null cmCol))
    (progn
      (setq lay0 (vl-catch-all-apply 'vla-Item (list *layers* "0")))
      (if (not (vl-catch-all-error-p lay0))
        (setq cmCol (vl-catch-all-apply 'vla-get-TrueColor (list lay0)))
      )
    )
  )
  (if (and cmCol (not (vl-catch-all-error-p cmCol)))
    (progn
      (vla-put-ColorIndex cmCol aci)
      (setq r (vla-get-Red cmCol)
            g (vla-get-Green cmCol)
            b (vla-get-Blue cmCol))
      (vl-catch-all-apply 'vlax-release-object (list cmCol))
      (list r g b)
    )
    nil
  )
)

;; --------------------------------------------------------------------------
;; Helper: Lay ma mau ACI tu 1 doi tuong duoc Pick tren man hinh
;; Tra ve so nguyen 1-255 hoac nil neu doi tuong dang dung TrueColor / ByBlock
;; --------------------------------------------------------------------------
(defun CCL:GetACIFromEntity (ent *layers* / obj cmCol cmMethod cIdx layName layObj layCol)
  (setq obj (vl-catch-all-apply 'vlax-ename->vla-object (list ent)))
  (if (and obj (not (vl-catch-all-error-p obj)) (vlax-property-available-p obj 'TrueColor))
    (progn
      (setq cmCol    (vla-get-TrueColor obj)
            cmMethod (vla-get-ColorMethod cmCol)
            cIdx     (vla-get-ColorIndex cmCol))
      (cond
        ;; Mau ACI truc tiep (acColorMethodByACI = 195)
        ((= cmMethod 195)
         cIdx
        )
        ;; Mau ByLayer (acColorMethodByLayer = 192) -> doc mau tu Layer
        ((= cmMethod 192)
         (setq layName (vla-get-Layer obj)
               layObj  (vl-catch-all-apply 'vla-Item (list *layers* layName)))
         (if (not (vl-catch-all-error-p layObj))
           (progn
             (setq layCol (vla-get-TrueColor layObj))
             (if (= (vla-get-ColorMethod layCol) 195)
               (progn
                 (princ (strcat "\n>> Doi tuong dang de ByLayer -> Lay mau cua Layer ["
                                layName "] = ACI " (itoa (vla-get-ColorIndex layCol))))
                 (vla-get-ColorIndex layCol)
               )
               (progn
                 (princ (strcat "\n>> Layer [" layName "] cua doi tuong khong dung mau ACI."))
                 nil
               )
             )
           )
           nil
         )
        )
        ;; Mau TrueColor (194) hoac ByBlock (193)
        ((= cmMethod 194)
         (princ (strcat "\n>> Doi tuong nay da o dang RGB ("
                        (itoa (vla-get-Red cmCol)) ","
                        (itoa (vla-get-Green cmCol)) ","
                        (itoa (vla-get-Blue cmCol)) ")."))
         nil
        )
        (t
         (princ "\n>> Doi tuong dang de ByBlock, khong xac dinh duoc so mau ACI.")
         nil
        )
      )
    )
    nil
  )
)

;; --------------------------------------------------------------------------
;; Helper: Kiem tra va chuyen mau 1 doi tuong sang RGB neu trung targetACI
;; Tra ve T neu co thay doi, nil neu khong
;; --------------------------------------------------------------------------
(defun CCL:ConvertEntityColor (obj targetACI rgb mode targetLayers /
                               changed objName cmCol cmMethod cIdx
                               entLayer matchByLayer r g b
                               llCol llMethod llIdx bgCol bgMethod bgIdx)
  (setq changed nil
        r       (car rgb)
        g       (cadr rgb)
        b       (caddr rgb)
  )
  (if (and obj
           (vlax-write-enabled-p obj)
           (vlax-property-available-p obj 'TrueColor T))
    (progn
      (setq objName (vla-get-ObjectName obj))
      (if (/= objName "AcDbViewport")
        (progn
          (setq cmCol (vl-catch-all-apply 'vla-get-TrueColor (list obj)))
          (if (and cmCol (not (vl-catch-all-error-p cmCol)))
            (progn
              (setq cmMethod     (vla-get-ColorMethod cmCol)
                    cIdx         (vla-get-ColorIndex cmCol)
                    entLayer     (strcase (vla-get-Layer obj))
                    matchByLayer (and (= mode "Yes")
                                      (= cmMethod 192)
                                      (member entLayer targetLayers))
              )
              (if (or (and (= cmMethod 195) (= cIdx targetACI))
                      matchByLayer)
                (progn
                  (vla-SetRGB cmCol r g b)
                  (if (not (vl-catch-all-error-p (vl-catch-all-apply 'vla-put-TrueColor (list obj cmCol))))
                    (setq changed T)
                  )
                )
              )
              (vl-catch-all-apply 'vlax-release-object (list cmCol))
            )
          )

          ;; Xu ly them LeaderLineColor neu la MLeader
          (if (and (= objName "AcDbMLeader")
                   (vlax-property-available-p obj 'LeaderLineColor T))
            (progn
              (setq llCol (vl-catch-all-apply 'vla-get-LeaderLineColor (list obj)))
              (if (and llCol (not (vl-catch-all-error-p llCol)))
                (progn
                  (setq llMethod (vla-get-ColorMethod llCol)
                        llIdx    (vla-get-ColorIndex llCol))
                  (if (or (and (= llMethod 195) (= llIdx targetACI))
                          (and (= mode "Yes")
                               (= llMethod 192)
                               (member (strcase (vla-get-Layer obj)) targetLayers)))
                    (progn
                      (vla-SetRGB llCol r g b)
                      (if (not (vl-catch-all-error-p (vl-catch-all-apply 'vla-put-LeaderLineColor (list obj llCol))))
                        (setq changed T)
                      )
                    )
                  )
                  (vl-catch-all-apply 'vlax-release-object (list llCol))
                )
              )
            )
          )

          ;; Xu ly them BackgroundColor neu la Hatch co gan mau nen ACI
          (if (and (= objName "AcDbHatch")
                   (vlax-property-available-p obj 'BackgroundColor T))
            (progn
              (setq bgCol (vl-catch-all-apply 'vla-get-BackgroundColor (list obj)))
              (if (and bgCol (not (vl-catch-all-error-p bgCol)))
                (progn
                  (setq bgMethod (vla-get-ColorMethod bgCol)
                        bgIdx    (vla-get-ColorIndex bgCol))
                  (if (and (= bgMethod 195) (= bgIdx targetACI))
                    (progn
                      (vla-SetRGB bgCol r g b)
                      (if (not (vl-catch-all-error-p (vl-catch-all-apply 'vla-put-BackgroundColor (list obj bgCol))))
                        (setq changed T)
                      )
                    )
                  )
                  (vl-catch-all-apply 'vlax-release-object (list bgCol))
                )
              )
            )
          )
        )
      )
    )
  )
  changed
)

;; --------------------------------------------------------------------------
;; Lenh chinh: CCL
;; --------------------------------------------------------------------------
(defun c:CCL ( / *error* *acad* *doc* *blocks* *layers* oldCmd lockedLayers
                 res pickEnt dlgColor targetACI rgb mode
                 lay layName layCol targetLayers changedLayCount
                 blk blkName obj atts totalCount changedCount blkCount)

  ;; Ham quan ly loi va khoi phuc trang thai
  (defun *error* (msg)
    (if lockedLayers
      (foreach lay lockedLayers
        (vl-catch-all-apply 'vla-put-Lock (list lay :vlax-true))
      )
    )
    (if oldCmd (setvar "CMDECHO" oldCmd))
    (if *doc* (vla-EndUndoMark *doc*))
    (if (and msg (not (member msg '("Function cancelled" "quit / exit abort"))))
      (princ (strcat "\n[CCL] Loi: " msg))
    )
    (princ)
  )

  (setq *acad*   (vlax-get-acad-object)
        *doc*    (vla-get-ActiveDocument *acad*)
        *blocks* (vla-get-Blocks *doc*)
        *layers* (vla-get-Layers *doc*)
        oldCmd   (getvar "CMDECHO")
  )
  (setvar "CMDECHO" 0)

  ;; 1. Nhap so mau ACI (1-255) hoac Pick / Bang mau
  (setq targetACI nil)
  (while (null targetACI)
    (initget 6 "Pick Dialog")
    (setq res (getint "\n[CCL] Nhap so mau ACI can doi sang RGB (1-255) hoac [Pick doi tuong (P)/Bang mau (D)]: "))
    (cond
      ((null res)
       ;; Nguoi dung nhan Enter bo qua -> huy lenh
       (princ "\n>> Da huy lenh CCL.")
       (setvar "CMDECHO" oldCmd)
       (exit)
      )
      ((= res "Pick")
       (setq pickEnt (car (entsel "\nChon 1 doi tuong de lay so mau ACI: ")))
       (if pickEnt
         (setq targetACI (CCL:GetACIFromEntity pickEnt *layers*))
         (princ "\n>> Khong chon duoc doi tuong nao.")
       )
      )
      ((= res "Dialog")
       (setq dlgColor (acad_colordlg 7 nil))
       (if (and dlgColor (<= 1 dlgColor 255))
         (setq targetACI dlgColor)
         (princ "\n>> Chua chon mau ACI hop le.")
       )
      )
      ((and (numberp res) (<= 1 res 255))
       (setq targetACI res)
      )
      (t
       (princ "\n>> Ma mau ACI phai la so nguyen tu 1 den 255!")
      )
    )
  )

  ;; 2. Quy doi ACI sang RGB tuong ung
  (setq rgb (CCL:ACI->RGB targetACI *acad* *layers*))
  (if (null rgb)
    (progn
      (princ (strcat "\n[CCL] Khong the lay gia tri RGB cho ma mau ACI " (itoa targetACI) "."))
      (setvar "CMDECHO" oldCmd)
      (exit)
    )
  )

  (princ (strcat "\n>> Mau ACI [" (itoa targetACI) "] tuong ung voi RGB: ("
                 (itoa (car rgb)) ", " (itoa (cadr rgb)) ", " (itoa (caddr rgb)) ")"))

  ;; 3. Lua chon xu ly cac doi tuong dang de ByLayer co Layer mang mau nay
  (initget "No Yes Layer")
  (setq mode (getkword (strcat "\nXu ly doi tuong ByLayer co Layer mau " (itoa targetACI)
                               "? [Khong (N) / Doi doi tuong (Y) / Doi mau Layer (L)] <N>: ")))
  (if (null mode) (setq mode "No"))

  ;; 4. Bat dau thuc thi
  (vla-StartUndoMark *doc*)
  (princ (strcat "\n>> Dang chuyen doi mau ACI [" (itoa targetACI) "] sang RGB("
                 (itoa (car rgb)) "," (itoa (cadr rgb)) "," (itoa (caddr rgb)) ")..."))

  ;; A. Mo khoa tam thoi cac Layer bi Lock & thu thap danh sach Layer co mau = targetACI
  (setq lockedLayers '()
        targetLayers '()
        changedLayCount 0
  )
  (vlax-for lay *layers*
    (setq layName (vla-get-Name lay))
    (if (not (wcmatch layName "*|*"))
      (progn
        (if (= (vla-get-Lock lay) :vlax-true)
          (progn
            (setq lockedLayers (cons lay lockedLayers))
            (vl-catch-all-apply 'vla-put-Lock (list lay :vlax-false))
          )
        )
        (setq layCol (vl-catch-all-apply 'vla-get-TrueColor (list lay)))
        (if (and (not (vl-catch-all-error-p layCol))
                 (= (vla-get-ColorMethod layCol) 195)
                 (= (vla-get-ColorIndex layCol) targetACI))
          (progn
            (setq targetLayers (cons (strcase layName) targetLayers))
            (if (= mode "Layer")
              (progn
                (vla-SetRGB layCol (car rgb) (cadr rgb) (caddr rgb))
                (if (not (vl-catch-all-error-p (vl-catch-all-apply 'vla-put-TrueColor (list lay layCol))))
                  (setq changedLayCount (1+ changedLayCount))
                )
              )
            )
          )
        )
        (if (and layCol (not (vl-catch-all-error-p layCol)))
          (vl-catch-all-apply 'vlax-release-object (list layCol))
        )
      )
    )
  )

  ;; B. Duyet ModelSpace, PaperSpace (Layouts) va tat ca Block definitions
  (setq totalCount   0
        changedCount 0
        blkCount     0
  )

  (vlax-for blk *blocks*
    (setq blkName (vla-get-Name blk))
    (if (and (= (vla-get-IsXRef blk) :vlax-false)
             (not (wcmatch blkName "*|*"))
             (not (wcmatch (strcase blkName) "`*D*")))
      (progn
        (setq blkCount (1+ blkCount))
        (vlax-for obj blk
          (setq totalCount (1+ totalCount))
          (if (CCL:ConvertEntityColor obj targetACI rgb mode targetLayers)
            (setq changedCount (1+ changedCount))
          )

          ;; Xu ly cac Attribute (ATTRIB) di kem BlockReference / MInsertBlock
          (if (and (vlax-property-available-p obj 'HasAttributes)
                   (= (vla-get-HasAttributes obj) :vlax-true))
            (progn
              (setq atts (vl-catch-all-apply 'vlax-invoke (list obj 'GetAttributes)))
              (if (and (not (vl-catch-all-error-p atts)) (listp atts))
                (foreach att atts
                  (setq totalCount (1+ totalCount))
                  (if (CCL:ConvertEntityColor att targetACI rgb mode targetLayers)
                    (setq changedCount (1+ changedCount))
                  )
                )
              )
            )
          )
        )
      )
    )
  )

  ;; C. Khoi phuc trang thai Lock cho cac Layer ban dau
  (if lockedLayers
    (foreach lay lockedLayers
      (vl-catch-all-apply 'vla-put-Lock (list lay :vlax-true))
    )
  )

  ;; 5. Ket thuc UndoMark, Regen va bao cao
  (vla-EndUndoMark *doc*)
  (vla-Regen *doc* (if (boundp 'acAllViewports) acAllViewports 1))
  (setvar "CMDECHO" oldCmd)

  (princ "\n========================================================")
  (princ (strcat "\n>> HOAN TAT [CCL]: Da quet " (itoa totalCount)
                 " doi tuong trong " (itoa blkCount) " khong gian/Block."))
  (princ (strcat "\n>> Mau nguon: ACI [" (itoa targetACI) "] -> RGB("
                 (itoa (car rgb)) ", " (itoa (cadr rgb)) ", " (itoa (caddr rgb)) ")."))
  (princ (strcat "\n>> So doi tuong da chuyen sang RGB: " (itoa changedCount) "."))
  (if (> changedLayCount 0)
    (princ (strcat "\n>> So Layer da chuyen mau sang RGB: " (itoa changedLayCount) "."))
  )
  (if (and (= changedCount 0) (= mode "No") targetLayers)
    (princ (strcat "\n>> Goi y: Co " (itoa (length targetLayers))
                   " Layer dang dung mau ACI " (itoa targetACI)
                   ". Neu muon doi ca net ByLayer tren cac Layer nay, hay chay lai [CCL] va chon Y hoac L."))
  )
  (princ "\n========================================================\n")
  (princ)
)

;; Lenh phu day du
(defun c:CHANGECOLOR () (c:CCL))

(princ "\n>> Da load CCL_Change color.lsp thanh cong! Go lenh [ CCL ] de su dung.")
(princ)
