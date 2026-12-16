(defun c:90 (/ ss1)
  (setq ss1 (ssget))(command "rotate" ss1 "" pause "90"))
(defun c:-90 (/ ss1)
  (setq ss1 (ssget))(command "rotate" ss1 "" pause "-90"))
(defun c:45 (/ ss1)
  (setq ss1 (ssget))(command "rotate" ss1 "" pause "45"))
(defun c:-45 (/ ss1)
  (setq ss1 (ssget))(command "rotate" ss1 "" pause "-45"))
(defun c:30 (/ ss1)
  (setq ss1 (ssget))(command "rotate" ss1 "" pause "30"))
(defun c:-30 (/ ss1)
  (setq ss1 (ssget))(command "rotate" ss1 "" pause "-30"))
(defun c:60 (/ ss1)
  (setq ss1 (ssget))(command "rotate" ss1 "" pause "60"))
(defun c:-60 (/ ss1)
  (setq ss1 (ssget))(command "rotate" ss1 "" pause "-60"))
(defun c:180 (/ ss1)
  (setq ss1 (ssget))(command "rotate" ss1 "" pause "180"))
(defun c:-180 (/ ss1)
  (setq ss1 (ssget))(command "rotate" ss1 "" pause "-180"))
;
(defun c:1 () (ssget) (command "change" "p" "" "p" "la" "1" ""))
(defun c:2 () (ssget) (command "change" "p" "" "p" "la" "2" ""))
(defun c:3 () (ssget) (command "change" "p" "" "p" "la" "3" ""))
(defun c:4 () (ssget) (command "change" "p" "" "p" "la" "4" ""))
(defun c:5 () (ssget) (command "change" "p" "" "p" "la" "5" ""))
(defun c:6 () (ssget) (command "change" "p" "" "p" "la" "6" ""))
(defun c:7 () (ssget) (command "change" "p" "" "p" "la" "7" ""))
(defun c:8 () (ssget) (command "change" "p" "" "p" "la" "8" ""))
(defun c:9 () (ssget) (command "change" "p" "" "p" "la" "9" ""))
(defun c:136 () (ssget) (command "change" "p" "" "p" "la" "136" ""))
;
(defun c:t1 () (ssget) (command "change" "p" "" "p" "la" "t1" ""))
(defun c:t2 () (ssget) (command "change" "p" "" "p" "la" "t2" ""))
(defun c:t3 () (ssget) (command "change" "p" "" "p" "la" "t3" ""))
(defun c:m1 () (ssget) (command "change" "p" "" "p" "la" "m1" ""))
(defun c:m2 () (ssget) (command "change" "p" "" "p" "la" "m2" ""))
(defun c:k1 () (ssget) (command "change" "p" "" "p" "la" "k1" ""))
(defun c:g1 () (ssget) (command "change" "p" "" "p" "la" "g1" ""))
(defun c:g2 () (ssget) (command "change" "p" "" "p" "la" "g2" ""))
(defun c:s1 () (ssget) (command "change" "p" "" "p" "la" "s1" ""))
(defun c:s2 () (ssget) (command "change" "p" "" "p" "la" "s2" ""))
(defun c:d1 () (ssget) (command "change" "p" "" "p" "la" "d1" ""))
(defun c:d2 () (ssget) (command "change" "p" "" "p" "la" "d2" ""))


(defun c:c () (ssget) (command "copy" "p" "" "m"))
(defun c:pu () (command "purge" "a" "*" "n"))
(defun c:D1 () (command "INSERT" "D1" PAUSE "1" "1" "0"))
(defun c:D2 () (command "INSERT" "D2" PAUSE "1" "1" "0"))
(defun c:D3 () (command "INSERT" "D3" PAUSE "1" "1" "0"))
(defun c:D4 () (command "INSERT" "D4" PAUSE "1" "1" "0"))
(defun c:LD () (command "LEADER" PAUSE PAUSE PAUSE "" "" "N"))
;;=============================================================================
(defun C:g (
/  ps1  ps2  pf1  pf2  pf3  pf4  pf5  pf6
   pf7  pf8  sb   sh   se   ang  old_osmode old_wid)
   (setq old_osmode (getvar "OSMODE"))
   (setq ps1 (getpoint "\nPick first point: "))
   (setq ps2 (getpoint ps1 "\nPick second point: "))
   (setq sb 150.5 sh 400.5 se 80.0)
   (setq ang (angle ps1 ps2))
   (setq pf1 (polar ps1 ang (- 0.0 se)))
   (setq pf2 (polar ps1 ang (/ (- (distance ps1 ps2) sb) 2.0) ))
   (setq pf3 (polar pf2 (+ ang (/ pi 2)) (/ sh 2.0)))
   (setq pf5 (polar pf2 ang sb))
   (setq pf4 (polar pf5 (- ang (/ pi 2)) (/ sh 2.0)))
   (setq pf6 (polar ps2 ang se))

   (setvar "OSMODE" 0)
   (setvar "BLIPMODE" 0)
   (setq old_wid (getvar "PLINEWID"))
   (setvar "PLINEWID" 0)

   (command "PLINE" pf1 pf2 pf3 pf4 pf5 pf6 "")

   (setvar "OSMODE" old_osmode)
   (setvar "BLIPMODE" 0)
   (setvar "PLINEWID" old_wid)
   (princ)
   )
;***************************************************************************
;*                                                                         *
;* NAME     :        X-DIMEXT.LSP                                          *
;*                                                                         *
;* FUNCTION :        ALLOWS TOU TO REVISE POSITION OF DIMENSION EXTENSION  *
;*                   "DEFINING POINT" ALONG ITS "X" AXIS                   *
;*                                                                         *
;* WRITTEN  :        D. RENNIE  ACER ENGINEERING  (SCOTLAND)               *
;*                   JANUARY 1992                                          *
;*                                                                         *
;***************************************************************************
(DEFUN XD ()
 (SETQ CMD (GETVAR "CMDECHO"))
 (SETVAR "CMDECHO" 0)
 (COMMAND "UCS" "W")
 (SETVAR "CMDECHO" 1)
 (PROMPT"\nSelect vertical dimension(s) extensions to be aligned")
 (SETQ SET (SSGET))
 (PROMPT"\nSelect new extension position")
 (SETQ P1 (GETPOINT))
 (SETQ X3 (CAR P1))
 (SETQ QUANT (SSLENGTH SET))
 (SETQ INDEX 0)
  (WHILE (< INDEX QUANT)
   (IF (AND(= "DIMENSION" (CDR (ASSOC 0 (SETQ A (ENTGET (SSNAME SET INDEX))))))
       )
    (PROGN
     (SETQ L13 (ASSOC 13 A))
     (SETQ M13 (CDR L13))
     (SETQ L14 (ASSOC 14 A))
     (SETQ M14 (CDR L14))
     (SETQ P13 (LIST 13 X3 (CADR M13) (CADDR M13)))
     (SETQ P14 (LIST 14 X3 (CADR M14) (CADDR M14)))
     (SETQ A (SUBST P13 L13 A))
     (SETQ A (SUBST P14 L14 A))
     (ENTMOD A)			
    )
   )
  (SETQ INDEX (+ INDEX 1))
 )
 (SETVAR "CMDECHO" 0)
 (COMMAND "UCS" "P")
 (SETVAR "CMDECHO" CMD)
 (PRINC)
)
(DEFUN C:XD () (XD) )
(DEFUN C:XX () (XD) )
(DEFUN C:SDD () (XD) )
;***************************************************************************
;*                                                                         *
;* NAME     :        Y-DIMEXT.LSP                                          *
;*                                                                         *
;* FUNCTION :        ALLOWS YOU TO REVISE POSITION OF DIMENSION EXTENSION  *
;*                   "DEFINING POINT" ALONG ITS "Y" AXIS                   *
;*                                                                         *
;* WRITTEN  :        D. RENNIE  ACER ENGINEERING  (SCOTLAND)               *
;*                   JANUARY 1992                                          *
;*                                                                         *
;***************************************************************************
(DEFUN YD ()
 (SETQ CMD (GETVAR "CMDECHO"))
 (SETVAR "CMDECHO" 0)
 (COMMAND "UCS" "W")
 (SETVAR "CMDECHO" 1)
 (PROMPT"\nSelect dimension(s) to be aligned")
 (SETQ SET (SSGET))
 (PROMPT"\nSelect new dimension position")
 (SETQ P1 (GETPOINT))
 (SETQ Y3 (CADR P1))
 (SETQ QUANT (SSLENGTH SET))
 (SETQ INDEX 0)
  (WHILE (< INDEX QUANT)
   (IF (AND(= "DIMENSION" (CDR (ASSOC 0 (SETQ A (ENTGET (SSNAME SET INDEX))))))
       )
    (PROGN
     (SETQ L13 (ASSOC 13 A))
     (SETQ M13 (CDR L13))
     (SETQ L14 (ASSOC 14 A))
     (SETQ M14 (CDR L14))
     (SETQ P13 (LIST 13 (CAR M13) Y3 (CADDR M13)))
     (SETQ T13 (CDR P13))
     (SETQ P14 (LIST 14 (CAR M14) Y3 (CADDR M14)))
     (SETQ A (SUBST P13 L13 A))
     (SETQ A (SUBST P14 L14 A))
     (ENTMOD A)			
    )
   )
  (SETQ INDEX (+ INDEX 1))
 )
 (SETVAR "CMDECHO" 0)
 (COMMAND "UCS" "P")
 (SETVAR "CMDECHO" CMD)
)
(DEFUN C:YD () (YD) )
(DEFUN C:YY () (YD) )
(DEFUN C:SDN () (YD) )
;*************************************************************************
;*                                                                       *
;* NAME     :        X-ALDIM.LSP                                         *
;*                                                                       *
;* FUNCTION :        ALLOWS GROUPS OF DIMENSIONS TO BE ALIGNED ALONG A   *
;*                   COMMON "X" AXIS.                                    *
;*                                                                       *
;* WRITTEN  :        D. RENNIE  ACER ENGINEERING  (SCOTLAND)             *
;*                   JANUARY 1992                                        *
;*                                                                       *
;*************************************************************************
(DEFUN C:XA ()
 (SETQ CMD (GETVAR "CMDECHO"))
 (SETVAR "CMDECHO" 0)
 (COMMAND "UCS" "W")
 (SETVAR "CMDECHO" 1)
 (PROMPT"\nSelect dimension(s) to be aligned")
 (SETQ SET (SSGET))
 (PROMPT"\nSelect new dimension position")
 (SETQ P1 (GETPOINT))
 (SETQ X3 (CAR P1))
 (SETQ QUANT (SSLENGTH SET))
 (SETQ INDEX 0)
  (WHILE (< INDEX QUANT)
   (IF (AND(= "DIMENSION" (CDR (ASSOC 0 (SETQ A (ENTGET (SSNAME SET INDEX))))))
       )
    (PROGN
     (SETQ L10 (ASSOC 10 A))
     (SETQ M10 (CDR L10))
     (SETQ L11 (ASSOC 11 A))
     (SETQ M11 (CDR L11))
     (SETQ P10 (LIST 10 X3 (CADR M10) (CADDR M10)))
     (SETQ A (SUBST P10 L10 A))
     (ENTMOD A)			
    )
   )
  (SETQ INDEX (+ INDEX 1))
 )
 (SETVAR "CMDECHO" 0)
 (COMMAND "UCS" "P")
 (SETVAR "CMDECHO" CMD)
)
;*************************************************************************
;*                                                                       *
;* NAME     :        Y-ALDIM.LSP                                         *
;*                                                                       *
;* FUNCTION :        ALLOWS GROUPS OF DIMENSIONS TO BE ALIGNED ALONG A   *
;*                   COMMON "Y" AXIS.                                    *
;*                                                                       *
;* WRITTEN  :        D. RENNIE  ACER ENGINEERING  (SCOTLAND)             *
;*                   JANUARY 1992                                        *
;*                                                                       *
;*************************************************************************
(DEFUN C:YA ()
 (SETQ CMD (GETVAR "CMDECHO"))
 (SETVAR "CMDECHO" 0)
 (COMMAND "UCS" "W")
 (SETVAR "CMDECHO" 1)
 (PROMPT"\nSelect dimension(s) to be aligned")
 (SETQ SET (SSGET))
 (PROMPT"\nSelect new dimension position")
 (SETQ P1 (GETPOINT))
 (SETQ Y3 (CADR P1))
 (SETQ QUANT (SSLENGTH SET))
 (SETQ INDEX 0)
  (WHILE (< INDEX QUANT)
   (IF (AND(= "DIMENSION" (CDR (ASSOC 0 (SETQ A (ENTGET (SSNAME SET INDEX))))))
       )
    (PROGN
     (SETQ L10 (ASSOC 10 A))
     (SETQ M10 (CDR L10))
     (SETQ P10 (LIST 10 (CAR M10) Y3 (CADDR M10)))
     (SETQ A (SUBST P10 L10 A))
     (ENTMOD A)			
    )
   )
  (SETQ INDEX (+ INDEX 1))
 )
 (SETVAR "CMDECHO" 0)
 (COMMAND "UCS" "P")
 (SETVAR "CMDECHO" CMD)
)
;;;**************************DAT BAC THANG****************************
(defun C:sb (/ Cm Bl startb p cao buoc endb inc)
(setq buoc 0 endb 0 inc 1)
 (setq Cm (getvar "CMDECHO"))
 (setq Bl (getvar "BLIPMODE"))
 (setvar "CMDECHO" 0)
 (setvar "BLIPMODE" 0)
 (setq endb (getint "\nSè bËc cÇn ®¸nh sè :"))
 (setq buoc (getint "\nBËc ®Çu tiªn lµ sè mÊy ?"))
 (princ "\nChiÒu cao ch÷ <")
    (princ s)
    (setq cao (getint ">:")) 
;;(setq cao (getint "\nChiÒu cao ch÷ :"))
(if cao nil (setq cao s))
(while (<= buoc endb)
 	 (initget 1)
	 (setq p (getpoint "\nChØ ®iÓm ®Æt Text :"))
	 (initget 1)
	 (command "Text" "BC" p cao "" buoc)
	(setq buoc (+ buoc inc))
	(setq s cao)
);end of while
 (setvar "CMDECHO" Cm)
 (setvar "BLIPMODE" Bl)
)
;;;************************CUA XOA***************************
(defun cuaxoa (/ g1 g2 ss1 olderr nterr l i temp e1 e2 new old dd dc)

    (defun nterr (s)
	(command "_.UCS" "" "_.UNDO" "E")
	(setvar "cmdecho" 1)
	(setvar "blipmode" 0)
	(setq *error* olderr)
	(setq g1 nil g2 nil ss1 nil e1 nil e2 nil olderr nil 
		nterr nil temp nil i nil l nil new nil old nil dd nil dc nil)
	(princ)
    )

    (defun tim_in (dt / p01 p02 ktra)
	(setq p01 (cdr (assoc 10 (entget dt))))
	(setq p02 (cdr (assoc 11 (entget dt))))
	(setq ktra T)
	(if (and (> (car p01) (car g1)) (< (car p01) (car g2)) 
		 (> (cadr p01) (cadr g1)) (< (cadr p01) (cadr g2)))
	    (setq ktra nil)
	)
	(if (and (> (car p02) (car g1)) (< (car p02) (car g2)) 
		 (> (cadr p02) (cadr g1)) (< (cadr p02) (cadr g2)))
	    (setq ktra nil)
	)
	ktra
   )

   (defun timdt (dt1 dt2 / p01 p02)
	(setq p01 (cdr (assoc 10 (entget dt2))))
	(setq p02 (cdr (assoc 11 (entget dt2))))
	(setvar "ucsicon" 0)
	(command "_.UCS" "E" dt1)
	(setq p01 (trans p01 0 1))
	(setq p02 (trans p02 0 1))
	(command "_.UCS" "")
	(setvar "ucsicon" 1)
	(if (and (equal (cadr p01) 0 0.001) (equal (cadr p02) 0 0.001))
		T
		nil
	)
   )

    (defun tim_out (dt / p01 p02 kt)
	(setq p01 (cdr (assoc 10 (entget dt))))
	(setq p02 (cdr (assoc 11 (entget dt))))
	(if (and (> (car p01) (car g1)) (< (car p01) (car g2)) 
		 (> (cadr p01) (cadr g1)) (< (cadr p01) (cadr g2)))
	    (setq kt p02)
	)
	(if (and (> (car p02) (car g1)) (< (car p02) (car g2)) 
		 (> (cadr p02) (cadr g1)) (< (cadr p02) (cadr g2)))
	    (setq kt p01)
	)
	kt	
   )

    (setvar "cmdecho" 0)
    (setq olderr *error* *error* nterr)
    (command "_.UNDO" "G" "_.UCS" "")
    (while (null ss1)
	(princ "\nChon cua muon xoa...")
	(initget 1)
	(setq g1 (getpoint "\n>Goc thu nhat:"))
	(initget (+ 1 32))
	(setq g2 (getcorner g1 "\n>Goc thu hai:"))
        (setq ss1 (ssget "c" g1 g2 '((0 . "LINE"))))
	(if (null ss1) (princ "\nKhong tim thay doi tuong!"))
    )
    
    (setq temp (list (min (car g1) (car g2)) (min (cadr g1) (cadr g2)))
	  g2 (list (max (car g1) (car g2)) (max (cadr g1) (cadr g2)))
	  g1 temp)
    (setq ss1 (ssget "w" g1 g2))
    (if ss1 (command "_.ERASE" ss1 ""))
    (setq ss1 (ssget "c" g1 g2 '((0 . "LINE"))))
    
    (setvar "blipmode" 0)
	(setq i 0 l (sslength ss1))
	(while (< i l)
	   (if (tim_in (ssname ss1 i))
	      (progn 
		    (ssdel (ssname ss1 i) ss1)
		    (setq i 0 l (1- l))
	      )	
	      (setq i (1+ i))
	   )
	)
	(setq l (sslength ss1))
      (while (>= l 2)
	(setq e1 (ssname ss1 0))
	(ssdel e1 ss1)
	(setq e2 nil i 0 l (sslength ss1))
	    (while (< i l) 
		(if (timdt e1 (ssname ss1 i))
		    (progn
			(setq e2 (ssname ss1 i))
		     	(setq dd (tim_out e1))
		     	(setq dc (tim_out e2))
		    )
		)
		(setq i (1+ i))
	    )
	    (if e2 (progn
		        (ssdel e2 ss1)			
		        (command "_.ERASE" e2 "")
			(setq temp (entget e1))
			(setq old (assoc 10 temp))
			(setq new (cons 10 dd))
			(setq temp (subst new old temp))
			(entmod temp)
			(setq temp (entget e1))
			(setq old (assoc 11 temp))
			(setq new (cons 11 dc))
			(setq temp (subst new old temp))
			(entmod temp)
			(redraw e1)
			(setq l (sslength ss1))
		   )
	    )
	)

	(command "_.UCS" "" "_.UNDO" "E")
	(setvar "cmdecho" 1)
        (setvar "blipmode" 0)
	(setq *error* olderr)
	(princ)
 
)

(DEFUN C:CX     () (CUAXOA) )
;;;***********************GACH CHAN TEXT***************************
(defun c:GC ()
    (setvar "cmdecho" 0)
    (setq olderr *error* *error* myerror)
    (prompt "\nHay chon dong TEXT !... ")
    (prompt "\nSelect objects: ")
    (command "select" "au" pause)
    (setq sstxt (ssget "p")
          sslen (sslength sstxt)
          ctr 0
    )
    (command ".undo" "mark")
    (while (< ctr sslen)
           (setq listxt (entget (ssname sstxt ctr))
                 txttxt (cdr (assoc 1 listxt))
                 enttxt (cdr (assoc 0 listxt))
           )
           (if (= enttxt "TEXT")
               (progn
                   (setq testxt (substr txttxt 1 3))
                   (if (or (= testxt "%%u") (= testxt "%%U"))
                       (setq newtxt (substr txttxt 4))
                       (setq newtxt (strcat "%%u" txttxt))
                   )
                   (setq listxt (subst (cons 1 newtxt) (assoc 1 listxt) listxt))
                   (entmod listxt)
                )
            )
            (setq ctr (1+ ctr))
    )
    (setq *error* olderr)
    (setvar "cmdecho" 1)
    (princ)
)
;;;
;;;***********************CONG TRU*************************
(defun c:ct ()
    (setvar "cmdecho" 0)
    (setq olderr *error* *error* myerror)
    (prompt "\nHay chon dong TEXT !... ")
    (prompt "\nSelect objects: ")
    (command "select" "au" pause)
    (setq sstxt (ssget "p")
          sslen (sslength sstxt)
          ctr 0
    )
    (command ".undo" "mark")
    (while (< ctr sslen)
           (setq listxt (entget (ssname sstxt ctr))
                 txttxt (cdr (assoc 1 listxt))
                 enttxt (cdr (assoc 0 listxt))
           )
           (if (= enttxt "TEXT")
               (progn
                   (setq testxt (substr txttxt 1 3))
                   (if (or (= testxt "%%p") (= testxt "%%P"))
                       (setq newtxt (substr txttxt 4))
                       (setq newtxt (strcat "%%p" txttxt))
                   )
                   (setq listxt (subst (cons 1 newtxt) (assoc 1 listxt) listxt))
                   (entmod listxt)
                )
            )
            (setq ctr (1+ ctr))
    )
    (setq *error* olderr)
    (setvar "cmdecho" 1)
    (princ)
)
;;;
;;;*************************DAU PHI***************************
(defun c:ff ()
    (setvar "cmdecho" 0)
    (setq olderr *error* *error* myerror)
    (prompt "\nHay chon dong TEXT !... ")
    (prompt "\nSelect objects: ")
    (command "select" "au" pause)
    (setq sstxt (ssget "p")
          sslen (sslength sstxt)
          ctr 0
    )
    (command ".undo" "mark")
    (while (< ctr sslen)
           (setq listxt (entget (ssname sstxt ctr))
                 txttxt (cdr (assoc 1 listxt))
                 enttxt (cdr (assoc 0 listxt))
           )
           (if (= enttxt "TEXT")
               (progn
                   (setq testxt (substr txttxt 1 3))
                   (if (or (= testxt "%%C") (= testxt "%%C"))
                       (setq newtxt (substr txttxt 4))
                       (setq newtxt (strcat "%%C" txttxt))
                   )
                   (setq listxt (subst (cons 1 newtxt) (assoc 1 listxt) listxt))
                   (entmod listxt)
                )
            )
            (setq ctr (1+ ctr))
    )
    (setq *error* olderr)
    (setvar "cmdecho" 1)
    (princ)
)
;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;************************TEXT BOX***************************
(defun C:TB (/ E1 ED EN PT1 PT2 PT3 PT4 PT1A
                   ANG1 ANG2 ITEMS OFFSET i LENGTH LENGTH1
                   OLDCOLR OLDLAY OLDLT)
(SETVAR "CMDECHO" 0)
(COMMAND "UNDO" "MARK")  ;UNDO MARKER
;(SETQ OLDCOLR (GETVAR "CECOLOR"))
;(SETQ OLDLAY (GETVAR "CLAYER"))
;(COMMAND "LAYER" "S" "0" "")
;;(COMMAND "COLOR" "7" "")
(SETQ OLDLT (GETVAR "CELTYPE"))
(COMMAND "LINETYPE" "S" "CONTINUOUS" "")
(PROMPT "\n \nDRAW BASIC DIMENSION TYPE BOX AROUND TEXT ITEMS : ")
(SETQ ITEMS (SSGET)) ; SELECT ITEMS
(SETQ i (SSLENGTH ITEMS)) ;COUNTER
(WHILE (> i 0)  ;WHILE ITEMS ARE LEFT
   (SETQ i (1- i))   ;DECREMENT COUNTER
   (SETQ EN (SSNAME ITEMS i)) ;GET NAME
   (SETQ ED (ENTGET EN))      ;GET ENTITY INFO
   (IF (= "TEXT" (CDR (ASSOC 0 ED)))
      (PROGN                  ;IF ENTITY IS TEXT
         (SETQ E1 ED)         ;SAVE A COPY
         (SETQ OFFSET (/ (CDR (ASSOC 40 ED)) 2))
         (SETQ ED (SUBST (CONS 72 2) (ASSOC 72 ED) ED)) ;MAKE TEXT RIGHT JUSTIFIED
         (ENTMOD ED)
         (SETQ ED (ENTGET EN)) ;UPDATE ENTITY DETAILS
         (SETQ PT1 (CDR (ASSOC 10 ED)))  ;LEFT ENDPOINT OF MODIFIED TEXT
         (SETQ PT2 (CDR (ASSOC 11 ED)))  ;RIGHT ENDPOINT OF MODIFIED TEXT
         (SETQ LENGTH (DISTANCE PT1 PT2));CALCULATE LENGTH OF STRING
         (SETQ ED E1)                    ;RESTORE ORIGINAL JUSTIFICATION
         (ENTMOD ED)
         (SETQ PT1A (CDR (ASSOC 10 ED)))  ;LOWER LEFT CORNER ORIGINAL STRING
         (SETQ ANG1 (CDR (ASSOC 50 ED))) ;RETRIEVE ANGLE OF TEXT
         (SETQ ANG2 (+ ANG1 (/ pi 2)))   ;SET PERPENDICULAR ANGLE
         (SETQ PT1B (POLAR PT1A (+ ANG1 pi ) OFFSET)) ;OFFSET FROM TEXT END
         (SETQ PT1 (POLAR PT1B (+ ANG2 pi) OFFSET))  ;OFFSET FROM BTM OF TEXT
         (SETQ  PT2  (POLAR  PT1  ANG1 (+ LENGTH (* 2 OFFSET))))
                                         ;CALC LOWER RIGHT CORNER OF BOX
         (SETQ LENGTH1 (+ (CDR (ASSOC 40 ED)) (* 2 OFFSET)))
                                         ;LENGTH OF BOX PERP TO TEXT
         (SETQ PT3 (POLAR PT2 ANG2 LENGTH1)) ;CALC UPPER RIGHT CORNER OF BOX
         (SETQ PT4 (POLAR PT1 ANG2 LENGTH1)) ;CALC UPPER LEFT CORNAR OF BOX
         (COMMAND "PLINE" PT1 PT2 PT3 PT4 "C");DRAW LINE AROUND TEXT
      )  ;END PROGN
      (PROMPT "\nTHIS IS NOT A TEXT ITEM ! ! ")
   )     ;END IF NOT A TEXT ITEM
)        ;END WHILE MORE ITEMS

   (SETVAR "HIGHLIGHT" 1)
   ;(COMMAND "LAYER" "S" OLDLAY "")
   ;(COMMAND "COLOR" (READ OLDCOLR))
   (COMMAND "LINETYPE" "S" OLDLT "")
   (SETVAR "CMDECHO" 1)
   (PRIN1)
)        ;BOXTXT
;;;*******************************END OF PROGRAM*******************************