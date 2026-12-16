;;  SPIN.lsp [command name: SPIN]
;;  To SPIN selected object(s) about specified base point by specified angle increment
;;    in either direction, repeatedly as desired, by pressing + for CCW rotation, - for CW.
;;  Offers value in POLARANG System Variable as initial default rotation increment;
;;    after first use, remembers User value and offers as default on subsequent use.
;;  Performs rotation immediately upon pressing + or - [without Enter/space].
;;  [Likewise, eXits immediately upon Enter/space to accept <eXit> default, or upon
;;    pressing x or X -- typing the word eXit (in any case combination) will "work," but
;;    only because it ignores e/E and responds upon entry of x/X, and does not await
;;    completion of the word.]
;;  With small angle increment, can be used as rotational "nudge" but with equal and
;;    and exact rotational increments, unlike nudging with Ctrl+ArrowKeys in grip-
;;    editing [affected by cursor location, zoom level/pixel size and/or Snap settings].
;;  Undo after completion undoes entire command [not just latest incremental rotation
;;    within it], restoring object(s) to position before selection.
;;  Kent Cooper, 8 January 2016

(defun C:SPIN (/ *error* doc svnames svvals spinss base input done)

  (defun *error* (errmsg)
    (if (not (wcmatch errmsg "Function cancelled,quit / exit abort,console break"))
      (princ (strcat "\nError: " errmsg))
    ); if
    (mapcar 'setvar svnames svvals); reset System Variables
    (vla-endundomark doc)
    (princ)
  ); defun - *error*

  (vla-startundomark (setq doc (vla-get-activedocument (vlax-get-acad-object))))
  (setq ; System Variable saving/resetting without separate variables for each:
    svnames '(osmode cmdecho)
    svvals (mapcar 'getvar svnames)
    *spinang ; global variable
      (cond
        ( (getangle
            (strcat
              "\nRotation increment angle <"
              (angtos (cond (*spinang) ((getvar 'polarang))))
              ">: "
            ); strcat
          ); getangle
        ); User-input condition
        (*spinang); Enter with prior value
        ((getvar 'polarang)); Enter on first use
      ); cond & *spinang
  ); setq
  (if
    (and
      (setq spinss (ssget "_:L")); anything not on locked Layer(s)
      (setq base (getpoint "\nRotation base point: "))
    ); and
    (progn ; then
      (mapcar 'setvar svnames '(0 0)); turn off Osnap, command echoing
      (prompt
        (strcat
          "\nPress + to rotate " (angtos *spinang) " CCW, "
          "- to rotate " (angtos *spinang) " CW, or <eXit>: "
        ); strcat
      ); prompt
      (while (not done)
        (setq input (grread T 12 1))
        (cond
          ((member input '((2 43) (2 45))); User pressed + [CCW] or - [CW]
            (command "_.rotate" spinss "" base (strcat (chr (cadr input)) (angtos *spinang)))
          ); + or - condition
          ((member input '((2 13) (2 32) (2 120) (2 88))) (setq done T))
            ; User pressed Enter, space, x or X -- stop (while) loop
        ); cond - grread possibilities
      ); while
    ); progn -- then
    (prompt "\nNothing selected, or no rotation base point specified.")
  ); if
  (mapcar 'setvar svnames svvals); reset System Variables
  (vla-endundomark doc)
  (princ)
); defun

(vl-load-com)
(prompt "\nType SPIN to Spin object(s) in angle increments in either direction.")