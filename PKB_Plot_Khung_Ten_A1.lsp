;;; ===================================================================
;;; PLOTKB v10 - Plot khung ten A1 trong Model space ra PDF, den-trang.
;;;   * Khoi dong MPL2 (cadviet): dung BLOCK INSERT + bounding box THAT
;;;     cua tung khung lam vung Window in -> khong lech khung.
;;;   * Xuat 1 PDF/file-vung trong thu muc PLOTKB_<ten file>\
;;;     (ten: STT__KT-MB-01.pdf — lay ma tu TEXT 'KT-' gan nhat trong khung)
;;;   * Cuoi cung chay merge_pdf.py de gop thanh 1 file duy nhat.
;;;   * CTB monochrome | A1 landscape | Fit to paper.
;;; Dung: APPLOAD -> mo DWG kien truc -> go PLOTKB
+++       -> chon 1 khung mau -> quet chon cac khung can in.
;;; ===================================================================
(vl-load-com)

(defun KB-box ( ent / lo hi )
  (vla-getboundingbox (vlax-ename->vla-object ent) 'lo 'hi)
  (list (vlax-safearray->list lo) (vlax-safearray->list hi))
)

;; ma ban ve 'KT-*' gan tam hop (x0,y0)-(x1,y1) nhat
(defun KB-code ( x0 y0 x1 y1 / cx cy best bd ss i e t p d )
  (setq cx (/ (+ x0 x1) 2.0) cy (/ (+ y0 y1) 2.0) best "" bd 1e20)
  (setq ss (ssget "_C" (list x0 y0) (list x1 y1) '((0 . "TEXT"))) i 0)
  (while (and ss (< i (sslength ss)))
    (setq e (ssname ss i) i (1+ i)
          t (vl-string-trim " " (cdr (assoc 1 (entget e)))))
    (if (= (substr t 1 3) "KT-")
      (progn
        (setq p (cdr (assoc 10 (entget e))))
        (setq d (+ (* (- (car p) cx) (- (car p) cx)) (* (- (cadr p) cy) (- (cadr p) cy))))
        (if (< d bd) (setq bd d best t))))
  )
  best
)

(defun c:PLOTKB ( / *doc* en ed fname ss i lst it lo hi x0 y0 x1 y1 code
                   outdir oldbp oldfd oldcmdecho j cfg pad sorted rowbuf prev-y )

  (setq *doc* (vla-get-ActiveDocument (vlax-get-acad-object)))

  ;; ---------- 1. Khung mau ----------
  (prompt "\nPLOTKB — chon 1 block KHUNG TEN mau:")
  (setq en (car (entsel)))
  (if (or (null en) (/= "INSERT" (cdr (assoc 0 (entget en)))))
    (progn (alert "Phai chon 1 block INSERT lam khung mau!") (exit)))
  (setq fname (cdr (assoc 2 (entget en))))
  (princ (strcat "\nKhung mau: \"" fname "\"."))

  ;; ---------- 2. Quet chon cac khung ----------
  (prompt "\nQuet chon TAT CA cac khung ten can in (Enter khi xong):")
  (setq ss (ssget (list '(0 . "INSERT") (cons 2 fname))))
  (if (null ss) (progn (alert (strcat "Trong vung quet khong co block \"" fname "\"!")) (exit)))

  ;; ---------- 3. Bbox that cua tung insert ----------
  (setq lst '() i 0)
  (repeat (sslength ss)
    (setq en (ssname ss i) i (1+ i))
    (setq lo (car (KB-box en)) hi (cadr (KB-box en)))
    (setq lst (cons (list (car lo) (cadr lo) (car hi) (cadr hi)) lst)))
  ;; sap xep: tren->duoi, trai->phai
  (setq lst (vl-sort lst '(lambda (a b) (> (cadr a) (cadr b)))))
  (setq sorted '() rowbuf '() prev-y nil)
  (foreach it lst
    (if (and prev-y (< (abs (- prev-y (cadr it))) (* 0.6 (- (cadddr it) (cadr it)))))
      (setq rowbuf (cons it rowbuf))
      (progn
        (setq sorted (append sorted (vl-sort rowbuf '(lambda (a b) (< (car a) (car b))))))
        (setq rowbuf (list it))))
    (setq prev-y (cadr it)))
  (setq lst (append sorted (vl-sort rowbuf '(lambda (a b) (< (car a) (car b))))))
  (princ (strcat "\nPLOTKB: " (itoa (length lst)) " khung se in."))

  ;; ---------- 4. Page setup ----------
  (setq cfg nil)
  (vlax-for ps (vla-get-PlotConfigurations *doc*)
    (if (= (vla-get-name ps) "PLOTKB-A1") (setq cfg ps)))
  (if (null cfg) (setq cfg (vla-add (vla-get-PlotConfigurations *doc*) "PLOTKB-A1")))
  (vla-put-ConfigName          cfg "DWG To PDF.pc3")
  (if (vl-catch-all-error-p
        (vl-catch-all-apply 'vla-put-CanonicalMediaName
          (list cfg "ISO_full_bleed_A1_(594.00_x_841.00_MM)")))
      (vl-catch-all-apply 'vla-put-CanonicalMediaName (list cfg "A1")))
  (vla-put-Orientation         cfg acPaperLandscape)
  (vla-put-PaperUnits          cfg acMillimeters)
  (vla-put-UseStandardScale    cfg :vlax-true)
  (vla-put-StdScaleType        cfg acScaleToFit)
  (vla-put-PlotCentered        cfg :vlax-true)
  (vla-put-StyleSheet          cfg "monochrome.ctb")
  (vla-put-PlotWithLineweights cfg :vlax-false)
  (vl-catch-all-apply 'vla-RefreshPlotDeviceInfo (list cfg))

  ;; ---------- 5. Thu muc xuat ----------
  (setq outdir (strcat (vl-filename-directory (getvar "DWGPREFIX"))
                       "PLOTKB_" (vl-filename-base (getvar "DWGNAME")) "\\"))
  (if (not (vl-file-directory-p outdir)) (vl-mkdir outdir))
  (setq pad (getreal "\nDem rong them xung quanh canh khung (mm model) <1000>: "))
  (if (null pad) (setq pad 1000.0))

  (setq oldbp (getvar "BACKGROUNDPLOT") oldfd (getvar "FILEDIA") oldcmdecho (getvar "CMDECHO"))
  (setvar "BACKGROUNDPLOT" 0)
  (setvar "FILEDIA" 0)
  (setvar "CMDECHO" 0)

  ;; ---------- 6. Plot tung khung ----------
  ;;   Chuoi -PLOT cho Model space (AutoCAD 2026):
  ;;     Detailed plotter configuration? <N>o
  ;;     Layout name: Model
  ;;     Page setup name: PLOTKB-A1
  ;;     Do you want to save changes? No
  ;;     Specify location of file: <pdf>
  ;;     (pc3 hoi them: Sheet options... mac dinh Enter)
  (setq j 0)
  (foreach it lst
    (setq x0 (- (car it) pad) y0 (- (cadr it) pad)
          x1 (+ (caddr it) pad) y1 (+ (cadddr it) pad))
    (vla-put-PlotType       cfg acWindow)
    (vla-put-WindowPoint    cfg (vlax-3d-point x0 y0 0.0))
    (vla-put-AltWindowPoint cfg (vlax-3d-point x1 y1 0.0))
    (setq code (KB-code x0 y0 x1 y1))
    (if (= code "") (setq code (strcat "SHEET-" (itoa (1+ j)))))
    (command "-PLOT" "No" "Model" "PLOTKB-A1" "No"
             (strcat outdir (if (< j 9) "0" "") (itoa (1+ j)) "_" code ".pdf")
             "" "" "")
    (setq j (1+ j))
    (princ (strcat "\n  [" (itoa j) "] " code))
  )

  (setvar "CMDECHO" oldcmdecho)
  (setvar "FILEDIA" oldfd)
  (setvar "BACKGROUNDPLOT" oldbp)
  (princ (strcat "\n>> XONG " (itoa j) " sheet -> " outdir))
  (princ "\n>> Gop thanh 1 file:  python merge_pdf.py \"<thu muc PLOTKB_..>\" ketqua.pdf")
  (princ)
)
