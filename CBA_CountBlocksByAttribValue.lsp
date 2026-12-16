;; Count Blocks by Attribute Value  -  Lee Mac

(defun CBA ( lst / att atx ent idx itm key rtn sel )
   (if (setq lst (mapcar 'strcase lst)
             sel (ssget "_X" (list '(0 . "INSERT") '(66 . 1) (if (= 1 (getvar 'cvport)) (cons 410 (getvar 'ctab)) '(410 . 

"Model"))))
       )
       (repeat (setq idx (sslength sel))
           (setq ent (ssname  sel (setq idx (1- idx)))
                 att (entnext ent)
                 atx (entget  att)
           )
           (while (= "ATTRIB" (cdr (assoc 0 atx)))
               (cond
                   (   (not (member (setq key (strcase (cdr (assoc 1 atx)))) lst)))
                   (   (setq itm (assoc key rtn))
                       (setq rtn (subst (cons key (1+ (cdr itm))) itm rtn))
                   )
                   (   (setq rtn (cons (cons key 1) rtn)))
               )
               (setq att (entnext att)
                     atx (entget  att)
               )
           )
       )
   )
   rtn
)





(defun c:test ( / key lst )
   (setq key '("EIDS" "ETV" "I/O")
         lst  (CountBlocksByAttribValue key)
   )
   (setq result (cdr
       (assoc (mapcar '(lambda ( k ) (cond ((cdr (assoc k lst))) (0))) key)
          '(
               ((0 1 0) . "OPT1")
               ((1 0 0) . "OPT2")
               ((1 0 1) . "OPT3")
               ((1 0 2) . "OPT4")
               ((1 0 3) . "OPT5")
               ((1 0 4) . "OPT6")
               ((1 0 5) . "OPT7")
               ((1 1 0) . "OPT8")
               ((1 1 1) . "OPT9")
               ((1 1 2) . "OPT10")
               ((1 1 3) . "OPT11")
           )
       )
   )
)
)