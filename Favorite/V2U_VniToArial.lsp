;;; ============================================================================
;;; V2U_VniToArial.lsp
;;; Lenh: VNI2UNI (hoac V2U)
;;;
;;; Chuc nang:
;;; - Chuyen toan bo Text Style su dung font VNI (*VNI*) ve font Arial mac dinh
;;;   (arial.ttf).
;;; - Chuyen toan bo noi dung chu VNI trong ban ve dang mo sang Unicode (Telex)
;;;   cho: TEXT, MTEXT, ATTRIB (trong Block), ATTDEF, DIMENSION (TextOverride),
;;;   MLEADER, va TABLE - tren ModelSpace, tat ca Layout (PaperSpace), va
;;;   ben trong cac Block (tru Xref).
;;; - Tu dong xu ly ma dinh dang MTEXT (\fVNI-...; -> \fArial...;) ma khong lam
;;;   hong cac ma \P, \C, \H, \S, \U+, %%, v.v.
;;; - An toan: Khong chuyen nham chu da la Unicode (vd: "Co giao" tren Arial).
;;; - Ho tro UNDO 1 buoc va tu dong mo/khoa lai cac Layer dang bi Lock.
;;; ============================================================================

(vl-load-com)

;;; ----------------------------------------------------------------------------
;;; 1. Bang ma VNI -> Unicode (\U+XXXX)
;;;    Moi phan tu: (ky_tu_dau_hoac_nil  ma_byte_VNI  ma_hex_Unicode)
;;; ----------------------------------------------------------------------------
(defun v2u:build-maps ( / raw entry k val )
  (if (and *v2u-map2* *v2u-map1*)
    nil
    (progn
      (setq *v2u-map2* nil
            *v2u-map1* nil
            ;; 8 ky tu VNI don khong bao gio trung voi tieng Viet Unicode Latin-1:
            ;; ae(230), oe/u+(246), y.(238), dd(241), AE(198), OE/U+(214), Y.(206), DD(209)
            *v2u-strict1* (list (chr 230) (chr 246) (chr 238) (chr 241)
                                (chr 198) (chr 214) (chr 206) (chr 209))
            raw '(
              ("a" 249 "00E1") ("a" 248 "00E0") ("a" 251 "1EA3") ("a" 245 "00E3")
              ("a" 239 "1EA1") ("a" 234 "0103") ("a" 233 "1EAF") ("a" 235 "1EB7")
              ("a" 232 "1EB1") ("a" 250 "1EB3") ("a" 252 "1EB5") ("a" 226 "00E2")
              ("a" 225 "1EA5") ("a" 224 "1EA7") ("a" 229 "1EA9") ("a" 227 "1EAB")
              ("a" 228 "1EAD") ("e" 249 "00E9") ("e" 248 "00E8") ("e" 251 "1EBB")
              ("e" 245 "1EBD") ("e" 239 "1EB9") ("e" 226 "00EA") ("e" 225 "1EBF")
              ("e" 224 "1EC1") ("e" 229 "1EC3") ("e" 227 "1EC5") ("e" 228 "1EC7")
              (nil 237 "00ED") (nil 236 "00EC") (nil 230 "1EC9") (nil 243 "0129")
              (nil 242 "1ECB") ("o" 249 "00F3") ("o" 248 "00F2") ("o" 251 "1ECF")
              ("o" 245 "00F5") ("o" 239 "1ECD") ("o" 226 "00F4") ("o" 225 "1ED1")
              ("o" 224 "1ED3") ("o" 229 "1ED5") ("o" 227 "1ED7") ("o" 228 "1ED9")
              (nil 244 "01A1") (244 249 "1EDB") (244 248 "1EDD") (244 251 "1EDF")
              (244 245 "1EE1") (244 239 "1EE3") ("u" 249 "00FA") ("u" 248 "00F9")
              ("u" 251 "1EE7") ("u" 245 "0169") ("u" 239 "1EE5") (nil 246 "01B0")
              (246 249 "1EE9") (246 248 "1EEB") (246 251 "1EED") (246 245 "1EEF")
              (246 239 "1EF1") ("y" 249 "00FD") ("y" 248 "1EF3") ("y" 251 "1EF7")
              ("y" 245 "1EF9") (nil 238 "1EF5") (nil 241 "0111") ("A" 217 "00C1")
              ("A" 216 "00C0") ("A" 219 "1EA2") ("A" 213 "00C3") ("A" 207 "1EA0")
              ("A" 202 "0102") ("A" 201 "1EAE") ("A" 203 "1EB6") ("A" 200 "1EB0")
              ("A" 218 "1EB2") ("A" 220 "1EB4") ("A" 194 "00C2") ("A" 193 "1EA4")
              ("A" 192 "1EA6") ("A" 197 "1EA8") ("A" 195 "1EAA") ("A" 196 "1EAC")
              ("E" 217 "00C9") ("E" 216 "00C8") ("E" 219 "1EBA") ("E" 213 "1EBC")
              ("E" 207 "1EB8") ("E" 194 "00CA") ("E" 193 "1EBE") ("E" 192 "1EC0")
              ("E" 197 "1EC2") ("E" 195 "1EC4") ("E" 196 "1EC6") (nil 205 "00CD")
              (nil 204 "00CC") (nil 198 "1EC8") (nil 211 "0128") (nil 210 "1ECA")
              ("O" 217 "00D3") ("O" 216 "00D2") ("O" 219 "1ECE") ("O" 213 "00D5")
              ("O" 207 "1ECC") ("O" 194 "00D4") ("O" 193 "1ED0") ("O" 192 "1ED2")
              ("O" 197 "1ED4") ("O" 195 "1ED6") ("O" 196 "1ED8") (nil 212 "01A0")
              (212 217 "1EDA") (212 216 "1EDC") (212 219 "1EDE") (212 213 "1EE0")
              (212 207 "1EE2") ("U" 217 "00DA") ("U" 216 "00D9") ("U" 219 "1EE6")
              ("U" 213 "0168") ("U" 207 "1EE4") (nil 214 "01AF") (214 217 "1EE8")
              (214 216 "1EEA") (214 219 "1EEC") (214 213 "1EEE") (214 207 "1EF0")
              ("Y" 217 "00DD") ("Y" 216 "1EF2") ("Y" 219 "1EF6") ("Y" 213 "1EF8")
              (nil 206 "1EF4") (nil 209 "0110")
            )
      )
      (foreach entry raw
        (setq val (strcat "\\U+" (caddr entry)))
        (cond
          ((null (car entry))
           (setq *v2u-map1* (cons (cons (chr (cadr entry)) val) *v2u-map1*))
          )
          ((numberp (car entry))
           (setq k (strcat (chr (car entry)) (chr (cadr entry))))
           (setq *v2u-map2* (cons (cons k val) *v2u-map2*))
          )
          (t
           (setq k (strcat (car entry) (chr (cadr entry))))
           (setq *v2u-map2* (cons (cons k val) *v2u-map2*))
          )
        )
      )
    )
  )
)

;;; ----------------------------------------------------------------------------
;;; 2. Tien ich xu ly ma Unicode & MTEXT
;;; ----------------------------------------------------------------------------
(defun v2u:vn-unicode-hex? (hex / c)
  (setq hex (strcase hex))
  (or
    (member hex '("0102" "0103" "0110" "0111" "0128" "0129"
                  "0168" "0169" "01A0" "01A1" "01AF" "01B0"))
    (wcmatch hex "1E[A-F][0-9A-F]")
  )
)

(defun v2u:has-vn-unicode? (str / i len ch code)
  (setq i 1 len (strlen str))
  (vl-catch-all-apply
    '(lambda ()
       (while (<= i len)
         (setq ch (substr str i 1)
               code (ascii ch))
         (cond
           ;; Ky tu Unicode tieng Viet truc tiep (LISPSYS=1/2)
           ((or (member code '(258 259 272 273 296 297 360 361 416 417 431 432))
                (and (>= code 7840) (<= code 7929)))
            (setq i (+ len 10)) ;; found -> break
           )
           ;; Ma \U+XXXX tieng Viet
           ((and (= ch "\\")
                 (<= (+ i 6) len)
                 (member (substr str (1+ i) 2) '("U+" "u+"))
                 (v2u:vn-unicode-hex? (substr str (+ i 3) 4)))
            (setq i (+ len 10)) ;; found -> break
           )
           (t (setq i (1+ i)))
         )
       )
     )
  )
  (> i (+ len 5))
)

(defun v2u:is-vni-font? (fontStr)
  (and fontStr
       (> (strlen fontStr) 0)
       (wcmatch (strcase fontStr) "*VNI*"))
)

;;; Thay the \fVNI-...; thanh \fArial...; va kiem tra xem chuoi co tag VNI khong
;;; Tra ve: (list newStr hasInlineVniTag)
(defun v2u:fix-inline-fonts (str / i len out ch nextCh semiPos body barPos fontName restPart hasVni)
  (setq i 1 len (strlen str) out "" hasVni nil)
  (while (<= i len)
    (setq ch (substr str i 1))
    (if (and (= ch "\\") (< i len))
      (progn
        (setq nextCh (substr str (1+ i) 1))
        (if (member nextCh '("f" "F"))
          (progn
            (setq semiPos (vl-string-search ";" str (+ i 1)))
            (if semiPos
              (progn
                (setq body (substr str (+ i 2) (- semiPos (+ i 1)))
                      barPos (vl-string-search "|" body))
                (if barPos
                  (setq fontName (substr body 1 barPos)
                        restPart (substr body (1+ barPos)))
                  (setq fontName body
                        restPart "")
                )
                (if (v2u:is-vni-font? fontName)
                  (setq hasVni t
                        out (strcat out "\\" nextCh "Arial" restPart ";"))
                  (setq out (strcat out (substr str i (- (+ semiPos 2) i))))
                )
                (setq i (+ semiPos 2))
              )
              (progn
                (setq out (strcat out ch nextCh)
                      i (+ i 2))
              )
            )
          )
          (progn
            (setq out (strcat out ch nextCh)
                  i (+ i 2))
          )
        )
      )
      (progn
        (setq out (strcat out ch)
              i (1+ i))
      )
    )
  )
  (list out hasVni)
)

;;; Kiem tra xem chuoi co dau hieu VNI ro rang khong (bo qua ma MTEXT)
(defun v2u:has-vni-markers? (str / i len ch nextCh semiPos c2 found)
  (setq i 1 len (strlen str) found nil)
  (while (and (not found) (<= i len))
    (setq ch (substr str i 1))
    (cond
      ((and (= ch "\\") (< i len))
       (setq nextCh (substr str (1+ i) 1))
       (cond
         ((member nextCh '("\\" "{" "}" "~" "P" "p" "L" "l" "O" "o" "K" "k"))
          (setq i (+ i 2)))
         ((and (member nextCh '("U" "u")) (<= (+ i 6) len) (= (substr str (+ i 2) 1) "+"))
          (setq i (+ i 7)))
         ((and (member nextCh '("M" "m")) (<= (+ i 7) len) (= (substr str (+ i 2) 1) "+"))
          (setq i (+ i 8)))
         ((member nextCh '("f" "F" "C" "c" "H" "h" "W" "w" "Q" "q" "T" "t" "A" "a" "S" "s"))
          (setq semiPos (vl-string-search ";" str (+ i 1)))
          (if semiPos
            (setq i (+ semiPos 2))
            (setq i (+ i 2))
          ))
         (t (setq i (+ i 2)))
       )
      )
      ((and (= ch "%") (< i len) (= (substr str (1+ i) 1) "%"))
       (setq i (+ i 3))
      )
      (t
       (setq c2 (if (< i len) (substr str i 2) ""))
       (if (or (assoc c2 *v2u-map2*)
               (member ch *v2u-strict1*))
         (setq found t)
         (setq i (1+ i))
       )
      )
    )
  )
  found
)

;;; Chuyen chuoi VNI -> Unicode (\U+XXXX), giu nguyen cac ma dieu khien MTEXT
(defun v2u:translate-vni (str / i len out ch nextCh semiPos c2 pair)
  (setq i 1 len (strlen str) out "")
  (while (<= i len)
    (setq ch (substr str i 1))
    (cond
      ((and (= ch "\\") (< i len))
       (setq nextCh (substr str (1+ i) 1))
       (cond
         ((member nextCh '("\\" "{" "}" "~" "P" "p" "L" "l" "O" "o" "K" "k"))
          (setq out (strcat out ch nextCh)
                i (+ i 2)))
         ((and (member nextCh '("U" "u")) (<= (+ i 6) len) (= (substr str (+ i 2) 1) "+"))
          (setq out (strcat out (substr str i 7))
                i (+ i 7)))
         ((and (member nextCh '("M" "m")) (<= (+ i 7) len) (= (substr str (+ i 2) 1) "+"))
          (setq out (strcat out (substr str i 8))
                i (+ i 8)))
         ((member nextCh '("f" "F" "C" "c" "H" "h" "W" "w" "Q" "q" "T" "t" "A" "a" "S" "s"))
          (setq semiPos (vl-string-search ";" str (+ i 1)))
          (if semiPos
            (setq out (strcat out (substr str i (- (+ semiPos 2) i)))
                  i (+ semiPos 2))
            (setq out (strcat out ch nextCh)
                  i (+ i 2))
          ))
         (t
          (setq out (strcat out ch nextCh)
                i (+ i 2)))
       )
      )
      ((and (= ch "%") (< i len) (= (substr str (1+ i) 1) "%"))
       (setq out (strcat out (substr str i (min 3 (1+ (- len i)))))
             i (+ i 3))
      )
      (t
       (setq c2 (if (< i len) (substr str i 2) ""))
       (cond
         ((setq pair (assoc c2 *v2u-map2*))
          (setq out (strcat out (cdr pair))
                i (+ i 2)))
         ((setq pair (assoc ch *v2u-map1*))
          (setq out (strcat out (cdr pair))
                i (1+ i)))
         (t
          (setq out (strcat out ch)
                i (1+ i)))
       )
      )
    )
  )
  out
)

;;; Ham tong hop xu ly 1 chuoi bat ky
(defun v2u:convert-string (str hasVniStyle / res fixedStr hasInlineVni newStr)
  (if (or (null str) (= str ""))
    str
    (progn
      (setq res (v2u:fix-inline-fonts str)
            fixedStr (car res)
            hasInlineVni (cadr res))
      (if (and (not (v2u:has-vn-unicode? fixedStr))
               (or hasVniStyle hasInlineVni (v2u:has-vni-markers? fixedStr)))
        (setq newStr (v2u:translate-vni fixedStr))
        (setq newStr fixedStr)
      )
      newStr
    )
  )
)

;;; ----------------------------------------------------------------------------
;;; 3. Chuyen doi TextStyle VNI -> Arial mac dinh
;;; ----------------------------------------------------------------------------
(defun v2u:convert-vni-styles ( *doc* / styles sty styName fontFile typeface
                                        bold italic charset pitch vniStyles cnt ent ed )
  (setq styles (vla-get-TextStyles *doc*)
        vniStyles nil
        cnt 0)
  (vlax-for sty styles
    (setq styName (vla-get-Name sty)
          fontFile (vla-get-FontFile sty)
          typeface "")
    (vl-catch-all-apply
      '(lambda ()
         (vla-GetFont sty 'typeface 'bold 'italic 'charset 'pitch)
       )
    )
    (if (or (v2u:is-vni-font? fontFile)
            (v2u:is-vni-font? typeface))
      (progn
        (setq vniStyles (cons (strcase styName) vniStyles))
        ;; Doi sang Arial mac dinh
        (vl-catch-all-apply
          '(lambda ()
             (vla-put-BigFontFile sty "")
             (vla-put-FontFile sty "arial.ttf")
             (vl-catch-all-apply
               '(lambda () (vla-SetFont sty "Arial" :vlax-false :vlax-false 0 34)))
           )
        )
        ;; Fallback DXF
        (vl-catch-all-apply
          '(lambda ()
             (setq ent (tblobjname "STYLE" styName))
             (if ent
               (progn
                 (setq ed (entget ent))
                 (if (assoc 3 ed)
                   (setq ed (subst (cons 3 "arial.ttf") (assoc 3 ed) ed))
                   (setq ed (append ed (list (cons 3 "arial.ttf"))))
                 )
                 (if (assoc 4 ed)
                   (setq ed (subst (cons 4 "") (assoc 4 ed) ed))
                 )
                 (setq ed (vl-remove-if '(lambda (x) (= (car x) 1071)) ed))
                 (entmod ed)
               )
             )
           )
        )
        (setq cnt (1+ cnt))
      )
    )
  )
  (list vniStyles cnt)
)

;;; ----------------------------------------------------------------------------
;;; 4. Lenh chinh: VNI2UNI va V2U
;;; ----------------------------------------------------------------------------
(defun v2u:run ( / *error* *doc* *blocks* *layers* oldCmd lockedLayers
                   styleRes vniStyles styleCnt txtCnt blk obj objName
                   styName isVniSty oldStr newStr att r c rows cols cellVal )

  (defun *error* (msg)
    (if lockedLayers
      (foreach lay lockedLayers
        (vl-catch-all-apply 'vla-put-Lock (list lay :vlax-true))
      )
    )
    (if oldCmd (setvar "CMDECHO" oldCmd))
    (if *doc* (vl-catch-all-apply 'vla-EndUndoMark (list *doc*)))
    (if (and msg (not (member msg '("Function cancelled" "quit / exit abort"))))
      (princ (strcat "\n[V2U] Loi: " msg))
    )
    (princ)
  )

  (v2u:build-maps)

  (setq *doc*    (vla-get-ActiveDocument (vlax-get-acad-object))
        *blocks* (vla-get-Blocks *doc*)
        *layers* (vla-get-Layers *doc*)
        oldCmd   (getvar "CMDECHO")
        txtCnt   0)
  (setvar "CMDECHO" 0)
  (vla-StartUndoMark *doc*)

  ;; Mo khoa tam cac Layer dang Lock
  (setq lockedLayers nil)
  (vlax-for lay *layers*
    (if (= (vla-get-Lock lay) :vlax-true)
      (progn
        (vla-put-Lock lay :vlax-false)
        (setq lockedLayers (cons lay lockedLayers))
      )
    )
  )

  ;; Buoc 1: Chuyen toan bo TextStyle VNI ve Arial mac dinh
  (setq styleRes  (v2u:convert-vni-styles *doc*)
        vniStyles (car styleRes)
        styleCnt  (cadr styleRes))

  ;; Buoc 2: Quet toan bo Block (ModelSpace, PaperSpace/Layout, Block dinh nghia)
  (vlax-for blk *blocks*
    (if (= (vla-get-IsXRef blk) :vlax-false)
      (vlax-for obj blk
        (setq objName (vla-get-ObjectName obj))
        (cond
          ;; TEXT, MTEXT, ATTDEF
          ((member objName '("AcDbText" "AcDbMText" "AcDbAttributeDefinition"))
           (setq styName (strcase (vla-get-StyleName obj))
                 isVniSty (member styName vniStyles)
                 oldStr (vla-get-TextString obj)
                 newStr (v2u:convert-string oldStr isVniSty))
           (if (/= newStr oldStr)
             (if (not (vl-catch-all-error-p
                        (vl-catch-all-apply 'vla-put-TextString (list obj newStr))))
               (setq txtCnt (1+ txtCnt))
             )
           )
          )

          ;; ATTRIB trong BlockReference
          ((= objName "AcDbBlockReference")
           (if (= (vla-get-HasAttributes obj) :vlax-true)
             (foreach att (vlax-invoke obj 'GetAttributes)
               (setq styName (strcase (vla-get-StyleName att))
                     isVniSty (member styName vniStyles)
                     oldStr (vla-get-TextString att)
                     newStr (v2u:convert-string oldStr isVniSty))
               (if (/= newStr oldStr)
                 (if (not (vl-catch-all-error-p
                            (vl-catch-all-apply 'vla-put-TextString (list att newStr))))
                   (setq txtCnt (1+ txtCnt))
                 )
               )
             )
           )
          )

          ;; MLEADER
          ((= objName "AcDbMLeader")
           (if (and (vlax-property-available-p obj 'ContentType)
                    (= (vla-get-ContentType obj) 2))
             (progn
               (setq styName ""
                     isVniSty nil)
               (vl-catch-all-apply
                 '(lambda () (setq styName (strcase (vla-get-TextStyleName obj)))))
               (setq isVniSty (member styName vniStyles)
                     oldStr (vla-get-TextString obj)
                     newStr (v2u:convert-string oldStr isVniSty))
               (if (/= newStr oldStr)
                 (if (not (vl-catch-all-error-p
                            (vl-catch-all-apply 'vla-put-TextString (list obj newStr))))
                   (setq txtCnt (1+ txtCnt))
                 )
               )
             )
           )
          )

          ;; DIMENSION (TextOverride)
          ((wcmatch objName "*Dimension*")
           (setq styName ""
                 isVniSty nil)
           (vl-catch-all-apply
             '(lambda () (setq styName (strcase (vla-get-TextStyle obj)))))
           (setq isVniSty (member styName vniStyles)
                 oldStr (vla-get-TextOverride obj))
           (if (and oldStr (/= oldStr ""))
             (progn
               (setq newStr (v2u:convert-string oldStr isVniSty))
               (if (/= newStr oldStr)
                 (if (not (vl-catch-all-error-p
                            (vl-catch-all-apply 'vla-put-TextOverride (list obj newStr))))
                   (setq txtCnt (1+ txtCnt))
                 )
               )
             )
           )
          )

          ;; TABLE
          ((= objName "AcDbTable")
           (setq rows (vla-get-Rows obj)
                 cols (vla-get-Columns obj)
                 r 0)
           (while (< r rows)
             (setq c 0)
             (while (< c cols)
               (setq cellVal (vl-catch-all-apply 'vla-GetText (list obj r c)))
               (if (and (not (vl-catch-all-error-p cellVal))
                        (= (type cellVal) 'STR)
                        (/= cellVal ""))
                 (progn
                   (setq styName ""
                         isVniSty nil)
                   (vl-catch-all-apply
                     '(lambda () (setq styName (strcase (vla-GetCellTextStyle obj r c)))))
                   (setq isVniSty (member styName vniStyles)
                         newStr (v2u:convert-string cellVal isVniSty))
                   (if (/= newStr cellVal)
                     (if (not (vl-catch-all-error-p
                                (vl-catch-all-apply 'vla-SetText (list obj r c newStr))))
                       (setq txtCnt (1+ txtCnt))
                     )
                   )
                 )
               )
               (setq c (1+ c))
             )
             (setq r (1+ r))
           )
          )
        )
      )
    )
  )

  ;; Khoa lai cac Layer ban dau
  (foreach lay lockedLayers
    (vl-catch-all-apply 'vla-put-Lock (list lay :vlax-true))
  )
  (setq lockedLayers nil)

  (vla-Regen *doc* acAllViewports)
  (vla-EndUndoMark *doc*)
  (setvar "CMDECHO" oldCmd)

  (princ (strcat "\n[V2U] Hoan tat: Da doi "
                 (itoa styleCnt) " Text Style VNI -> Arial, va chuyen "
                 (itoa txtCnt) " doi tuong chu VNI -> Unicode."))
  (princ)
)

(defun c:VNI2UNI () (v2u:run))
(defun c:V2U () (v2u:run))

(princ "\nDa tai V2U_VniToArial.lsp. Go lenh VNI2UNI hoac V2U de chay.")
(princ)
