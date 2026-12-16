(defun c:RLTF ( / doc layoutName fileName)
  (vl-load-com)
  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object)))
  (setq layoutName (getvar "ctab"))
  (setq fileName (vl-filename-base (getvar "dwgname")))
  (if (not (equal layoutName "Model"))
    (vla-put-Name
      (vla-Item (vla-get-Layouts doc) layoutName)
      fileName
    )
    (princ "\nCannot rename Model space layout.")
  )
  (princ)
)
