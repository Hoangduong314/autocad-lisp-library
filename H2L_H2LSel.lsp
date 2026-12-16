(defun C:HA2LSEL (/ lay)
;;; Selected Hatch + Associated polyline to Layer
 (if
   (setq lay (mydcl "Select Layers"
                    (vl-remove-if-not
                      'snvalid
                      (acad_strlsort (tablelist "Layer"))
                    ) ;_ end of vl-remove-if-not
             ) ;_ end of mydcl
   ) ;_ end of setq
    (progn
      (work-whith-selected-hatch
        (car lay)
     [color="red"]   t ;_ t or nil t - move associated polyline[/color]
        )
      (princ "\nDone!")
      (princ)
    ) ;_ end of progn
 ) ;_ end of if
) ;_ end of defun
(defun C:H2LSEL (/ lay)
;;; Selected Hatch to Layer
 (if
   (setq lay (mydcl "Select Layers"
                    (vl-remove-if-not
                      'snvalid
                      (acad_strlsort (tablelist "Layer"))
                    ) ;_ end of vl-remove-if-not
             ) ;_ end of mydcl
   ) ;_ end of setq
    (progn
      (work-whith-selected-hatch
        (car lay)
       [color="red"] nil ;_ t or nil t - move associated polyline[/color]
        )
      (princ "\nDone!")
      (princ)
    ) ;_ end of progn
 ) ;_ end of if
) ;_ end of defun