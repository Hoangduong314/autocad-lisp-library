(defun c:recount ( / cnt )
  (if
    (setq cnt (1- (itoa (sslength (ssget "x" '((0 . "INSERT")(2 . "CAR"))))))
    (setenv "blk_count" cnt)
    )
  )