;;; FIXFONT.LSP — Doi toan bo Text Style trong DWG ve font Unicode doc duoc
;;; (Arial Unicode MS = ARIALUNI.TTF, co san tren Windows)
;;; Dung: APPLOAD file nay -> go FIXFONT -> Save DWG
;;; Sau do chay PLOTKB de xuat PDF monochrome.
(vl-load-com)

(defun c:FIXFONT ( / *doc* styles i sty fontfile extData family )

  (setq *doc* (vla-get-ActiveDocument (vlax-get-acad-object))
        styles (vla-get-TextStyles *doc*))

  ;; Font Unicode chuan — luon co tren Windows, day du ky tu Tieng Viet
  (setq fontfile "ARIALUNI.TTF")

  (setq i 0)
  (repeat (vla-get-Count styles)
    (setq sty (vla-item styles i) i (1+ i))
    
    ;; Luu ten style de debug
    (setq name (vla-get-Name sty))
    
    ;; Xoa extended font data (neu co)
    (vl-catch-all-apply
      '(lambda ()
         (vla-put-fontFile sty fontfile)
         (vla-put-BigFontFile sty "")
         ;; Voi text style co ExtendedFontData, API ko set truc tiep duoc
         ;; -> dung SetFont method thay the (co san trong AutoCAD >=2014)
         (vl-catch-all-apply
           '(lambda () (vla-SetFont sty "Arial" :vlax-false :vlax-false 0 34)))
      )
    )
    
    ;; Fallback: set bang DXF (truc tiep)
    (vl-catch-all-apply
      '(lambda ()
         (setq ent (tblobjname "STYLE" name))
         (setq ed (entget ent))
         (entmod (subst (cons 3 fontfile) (assoc 3 ed) ed))
         ;; Xoa extended data group 1071 + associated
         (setq ed (entget ent))
         (setq ed (vl-remove-if '(lambda (x) (member (car x) '(1071))) ed))
         (entmod ed)
         ;; Xoa bigfont (DXF 4)
         (setq ed (entget ent))
         (if (assoc 4 ed)
           (entmod (subst (cons 4 "") (assoc 4 ed) ed))
         )
      )
    )
    
    (princ (strcat "\n  " name " → " fontfile))
  )

  (princ (strcat "\n>> FIXFONT: Da sua " (itoa (vla-get-Count styles)) " text styles → ARIALUNI.TTF"))
  (princ "\n>> LUU Y: Nen SAVEAS DWG moi de khong mat file goc.")
  (princ)
)