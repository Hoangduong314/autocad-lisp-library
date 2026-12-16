(setq
  charcodetable
   (list
     (cons "unicode"
	   (list "á"	       "à"	     "\\U+1EA3"
		 "ã"	       "\\U+1EA1"    "\\U+0103"
		 "\\U+1EAF"    "\\U+1EB7"    "\\U+1EB1"
		 "\\U+1EB3"    "\\U+1EB5"    "â"
		 "\\U+1EA5"    "\\U+1EA7"    "\\U+1EA9"
		 "\\U+1EAB"    "\\U+1EAD"    "é"
		 "è"	       "\\U+1EBB"    "\\U+1EBD"
		 "\\U+1EB9"    "ê"	     "\\U+1EBF"
		 "\\U+1EC1"    "\\U+1EC3"    "\\U+1EC5"
		 "\\U+1EC7"    "í"	     "ì"
		 "\\U+1EC9"    "\\U+0129"    "\\U+1ECB"
		 "ó"	       "ò"	     "\\U+1ECF"
		 "õ"	       "\\U+1ECD"    "ô"
		 "\\U+1ED1"    "\\U+1ED3"    "\\U+1ED5"
		 "\\U+1ED7"    "\\U+1ED9"    "\\U+01A1"
		 "\\U+1EDB"    "\\U+1EDD"    "\\U+1EDF"
		 "\\U+1EE1"    "\\U+1EE3"    "ú"
		 "ù"	       "\\U+1EE7"    "\\U+0169"
		 "\\U+1EE5"    "\\U+01B0"    "\\U+1EE9"
		 "\\U+1EEB"    "\\U+1EED"    "\\U+1EEF"
		 "\\U+1EF1"    "ý"	     "\\U+1EF3"
		 "\\U+1EF7"    "\\U+1EF9"    "\\U+1EF5"
		 "\\U+0111"    "Á"	     "À"
		 "\\U+1EA2"    "Ã"	     "\\U+1EA0"
		 "\\U+0102"    "\\U+1EAE"    "\\U+1EB6"
		 "\\U+1EB0"    "\\U+1EB2"    "\\U+1EB4"
		 "Â"	       "\\U+1EA4"    "\\U+1EA6"
		 "\\U+1EA8"    "\\U+1EAA"    "\\U+1EAC"
		 "É"	       "È"	     "\\U+1EBA"
		 "\\U+1EBC"    "\\U+1EB8"    "Ê"
		 "\\U+1EBE"    "\\U+1EC0"    "\\U+1EC2"
		 "\\U+1EC4"    "\\U+1EC6"    "Í"
		 "Ì"	       "\\U+1EC8"    "\\U+0128"
		 "\\U+1ECA"    "Ó"	     "Ò"
		 "\\U+1ECE"    "Õ"	     "\\U+1ECC"
		 "Ô"	       "\\U+1ED0"    "\\U+1ED2"
		 "\\U+1ED4"    "\\U+1ED6"    "\\U+1ED8"
		 "\\U+01A0"    "\\U+1EDA"    "\\U+1EDC"
		 "\\U+1EDE"    "\\U+1EE0"    "\\U+1EE2"
		 "Ú"	       "Ù"	     "\\U+1EE6"
		 "\\U+0168"    "\\U+1EE4"    "\\U+01AF"
		 "\\U+1EE8"    "\\U+1EEA"    "\\U+1EEC"
		 "\\U+1EEE"    "\\U+1EF0"    "Ý"
		 "\\U+1EF2"    "\\U+1EF6"    "\\U+1EF8"
		 "\\U+1EF4"    "\\U+0110"
		)
     )


     (cons "tcvn"
	   (list "¸"   "µ"   "¶"   "·"	 "¹"   "¨"   "¾"   "Æ"	 "»"
		 "¼"   "½"   "©"   "Ê"	 "Ç"   "È"   "É"   "Ë"	 "Ð"
		 "Ì"   "Î"   "Ï"   "Ñ"	 "ª"   "Õ"   "Ò"   "Ó"	 "Ô"
		 "Ö"   "Ý"   "×"   "Ø"	 "Ü"   "Þ"   "ã"   "ß"	 "á"
		 "â"   "ä"   "«"   "è"	 "å"   "æ"   "ç"   "é"	 "¬"
		 "í"   "ê"   "ë"   "ì"	 "î"   "ó"   "ï"   "ñ"	 "ò"
		 "ô"   "­"   "ø"   "õ"	 "ö"   "÷"   "ù"   "ý"	 "ú"
		 "û"   "ü"   "þ"   "®"	 "¸"   "µ"   "¶"   "·"	 "¹"
		 "¡"   "¾"   "Æ"   "»"	 "¼"   "½"   "¢"   "Ê"	 "Ç"
		 "È"   "É"   "Ë"   "Ð"	 "Ì"   "Î"   "Ï"   "Ñ"	 "£"
		 "Õ"   "Ò"   "Ó"   "Ô"	 "Ö"   "Ý"   "×"   "Ø"	 "Ü"
		 "Þ"   "ã"   "ß"   "á"	 "â"   "ä"   "¤"   "è"	 "å"
		 "æ"   "ç"   "é"   "¥"	 "í"   "ê"   "ë"   "ì"	 "î"
		 "ó"   "ï"   "ñ"   "ò"	 "ô"   "¦"   "ø"   "õ"	 "ö"
		 "÷"   "ù"   "ý"   "ú"	 "û"   "ü"   "þ"   "§"
		)
     )
     (cons "vni"
	   (list "aù"	"aø"   "aû"   "aõ"   "aï"   "aê"   "aé"
		 "aë"	"aè"   "aú"   "aü"   "aâ"   "aá"   "aà"
		 "aå"	"aã"   "aä"   "eù"   "eø"   "eû"   "eõ"
		 "eï"	"eâ"   "eá"   "eà"   "eå"   "eã"   "eä"
		 "í"	"ì"    "æ"    "ó"    "ò"    "où"   "oø"
		 "oû"	"oõ"   "oï"   "oâ"   "oá"   "oà"   "oå"
		 "oã"	"oä"   "ô"    "ôù"   "ôø"   "ôû"   "ôõ"
		 "ôï"	"uù"   "uø"   "uû"   "uõ"   "uï"   "ö"
		 "öù"	"öø"   "öû"   "öõ"   "öï"   "yù"   "yø"
		 "yû"	"yõ"   "î"    "ñ"    "AÙ"   "AØ"   "AÛ"
		 "AÕ"	"AÏ"   "AÊ"   "AÉ"   "AË"   "AÈ"   "AÚ"
		 "AÜ"	"AÂ"   "AÁ"   "AÀ"   "AÅ"   "AÃ"   "AÄ"
		 "EÙ"	"EØ"   "EÛ"   "EÕ"   "EÏ"   "EÂ"   "EÁ"
		 "EÀ"	"EÅ"   "EÃ"   "EÄ"   "Í"    "Ì"	   "Æ"
		 "Ó"	"Ò"    "OÙ"   "OØ"   "OÛ"   "OÕ"   "OÏ"
		 "OÂ"	"OÁ"   "OÀ"   "OÅ"   "OÃ"   "OÄ"   "Ô"
		 "ÔÙ"	"ÔØ"   "ÔÛ"   "ÔÕ"   "ÔÏ"   "UÙ"   "UØ"
		 "UÛ"	"UÕ"   "UÏ"   "Ö"    "ÖÙ"   "ÖØ"   "ÖÛ"
		 "ÖÕ"	"ÖÏ"   "YÙ"   "YØ"   "YÛ"   "YÕ"   "Î"
		 "Ñ"
		)
     )
     (cons "xuoc"
	   (list "a/s"	   "a/f"     "a/r"     "a/x"	 "a/j"
		 "a/w"	   "a/w/s"   "a/w/j"   "a/w/f"	 "a/w/r"
		 "a/w/x"   "a/m"     "a/m/s"   "a/m/f"	 "a/m/r"
		 "a/m/x"   "a/m/j"   "e/s"     "e/f"	 "e/r"
		 "e/x"	   "e/j"     "e/m"     "e/m/s"	 "e/m/f"
		 "e/m/r"   "e/m/x"   "e/m/j"   "i/s"	 "i/f"
		 "i/r"	   "i/x"     "i/j"     "o/s"	 "o/f"
		 "o/r"	   "o/x"     "o/j"     "o/m"	 "o/m/s"
		 "o/m/f"   "o/m/r"   "o/m/x"   "o/m/j"	 "/["
		 "/[/s"	   "/[/f"    "/[/r"    "/[/x"	 "/[/j"
		 "u/s"	   "u/f"     "u/r"     "u/x"	 "u/j"
		 "/]"	   "/]/s"    "/]/f"    "/]/r"	 "/]/x"
		 "/]/j"	   "y/s"     "y/f"     "y/r"	 "y/x"
		 "y/j"	   "/d"	     "A/S"     "A/F"	 "A/R"
		 "A/X"	   "A/J"     "A/W"     "A/W/S"	 "A/W/J"
		 "A/W/F"   "A/W/R"   "A/W/X"   "A/M"	 "A/M/S"
		 "A/M/F"   "A/M/R"   "A/M/X"   "A/M/J"	 "E/S"
		 "E/F"	   "E/R"     "E/X"     "E/J"	 "E/M"
		 "E/M/S"   "E/M/F"   "E/M/R"   "E/M/X"	 "E/M/J"
		 "I/S"	   "I/F"     "I/R"     "I/X"	 "I/J"
		 "O/S"	   "O/F"     "O/R"     "O/X"	 "O/J"
		 "O/M"	   "O/M/S"   "O/M/F"   "O/M/R"	 "O/M/X"
		 "O/M/J"   "/{"	     "/{/S"    "/{/F"	 "/{/R"
		 "/{/X"	   "/{/J"    "U/S"     "U/F"	 "U/R"
		 "U/X"	   "U/J"     "/}"      "/}/S"	 "/}/F"
		 "/}/R"	   "/}/X"    "/}/J"    "Y/S"	 "Y/F"
		 "Y/R"	   "Y/X"     "Y/J"     "/D"
		)
     )
     (cons "khongdau"
	   (list "a"   "a"   "a"   "a"	 "a"   "a"   "a"   "a"	 "a"
		 "a"   "a"   "a"   "a"	 "a"   "a"   "a"   "a"	 "e"
		 "e"   "e"   "e"   "e"	 "e"   "e"   "e"   "e"	 "e"
		 "e"   "i"   "i"   "i"	 "i"   "i"   "o"   "o"	 "o"
		 "o"   "o"   "o"   "o"	 "o"   "o"   "o"   "o"	 "o"
		 "o"   "o"   "o"   "o"	 "o"   "u"   "u"   "u"	 "u"
		 "u"   "u"   "u"   "u"	 "u"   "u"   "u"   "y"	 "y"
		 "y"   "y"   "y"   "d"	 "A"   "A"   "A"   "A"	 "A"
		 "A"   "A"   "A"   "A"	 "A"   "A"   "A"   "A"	 "A"
		 "A"   "A"   "A"   "E"	 "E"   "E"   "E"   "E"	 "E"
		 "E"   "E"   "E"   "E"	 "E"   "I"   "I"   "I"	 "I"
		 "I"   "O"   "O"   "O"	 "O"   "O"   "O"   "O"	 "O"
		 "O"   "O"   "O"   "O"	 "O"   "O"   "O"   "O"	 "O"
		 "U"   "U"   "U"   "U"	 "U"   "U"   "U"   "U"	 "U"
		 "U"   "U"   "Y"   "Y"	 "Y"   "Y"   "Y"   "D"
		)
     )
   )
  khongphainguyenam
   "q,w,r,t,p,s,d,f,g,h,j,k,l,z,x,c,v,b,n,m,Q,W,R,T,P,S,D,F,G,H,J,K,L,Z,X,C,V,B,N,M,1,2,3,4,5,6,7,8,9,0,=,$,%,^,&,(,),_,{,},|,;,:,,,<,>, "
  MaxCharacterSizeInBytes
   (apply
     'max
     (mapcar 'strlen
	     (apply 'append
		    (mapcar 'cdr charcodetable)
	     )
     )
   )
  ForceFromFontName
   nil
  ForceToFontName
   nil
  CharCodeLength
   134
  Max_Check_Detect_Font
   30
  FontNameList
   (mapcar 'car charcodetable)
  RealFontNameList
   (vl-remove-if
     '(lambda (x) (= x "khongdau"))
     FontNameList
   )
)

(defun call (str)
  (eval (read str))
)

(defun sublist (lst idx len / rtn)
  (setq	len (if	len
	      (min len (- (length lst) idx))
	      (- (length lst) idx)
	    )
	idx (+ idx len)
  )
  (repeat len
    (setq rtn (cons (nth (setq idx (1- idx)) lst) rtn))
  )
)

(defun create_convert_data_function (name1    name2    data1
				     data2    /	       combine
				     size     tmpcode  arguments
				     i	      tmp
				    )
  (setq
    combine   (mapcar 'cons data1 data2)
    size      MaxCharacterSizeInBytes
    tmpcode   ""
    arguments ""
    i	      0
  )

  (repeat MaxCharacterSizeInBytes
    (setq arguments (strcat arguments " ch" (itoa (setq i (1+ i)))))
  )

  (repeat MaxCharacterSizeInBytes
    (setq tmp (vl-remove-if
		'(lambda (x) (/= size (strlen (car x))))
		combine
	      )
    )
    (if	tmp
      (progn
	(call (strcat "(setq convert_data_"
		      name1
		      "_"
		      name2
		      "_"
		      (itoa size)
		      " tmp)"
	      )
	)
	(setq tmpcode (strcat tmpcode
			      "(setq found (assoc ch"
			      (itoa size)
			      " convert_data_"
			      name1
			      "_"
			      name2
			      "_"
			      (itoa size)
			      "))"
		      )
	)
      )
    )
    (setq size (1- size))
  )

  (call	(strcat	"\n(defun convert_charcode_"
		name1		   "_"
		name2		   " ("
		arguments	   " / found) (or"
		tmpcode		   ") found)"
	       )
  )

)

(defun initdata	(/ dict1 dict2 dict fromdata fromhoa tohoa fromthuong
		 tothuong)


  (foreach dict1 RealFontNameList
    (foreach dict2 FontNameList
      (if (/= dict1 dict2)
	(progn
	  (create_convert_data_function
	    dict1
	    dict2
	    (cdr (assoc dict1 charcodetable))
	    (cdr (assoc dict2 charcodetable))
	  )
	)
      )
    )
  )

  (foreach dict	FontNameList
    (setq fromdata   (cdr (assoc dict charcodetable))

	  fromhoa    fromdata
	  tohoa	     (sublist fromhoa (/ CharCodeLength 2) (/ CharCodeLength 2))
	  tohoa	     (append tohoa tohoa)

	  fromthuong fromdata
	  tothuong   (sublist fromthuong 0 (/ CharCodeLength 2))
	  tothuong   (append tothuong tothuong)
    )
    (create_convert_data_function
      dict
      (strcat dict "hoa")
      fromhoa
      tohoa
    )
    (create_convert_data_function
      dict
      (strcat dict "thuong")
      fromthuong
      tothuong
    )
  )

)


(defun TranslateString (str	 fromfont tofont   /	    kq
			index	 len	  lst1	   lst2	    lst4
			lst7	 found	  curchar  next
			function_name
		       )
  (setq	index 1
	len (strlen str)
	kq ""
	function_name
	 (call (strcat "convert_charcode_" fromfont "_" tofont)
	 )

  )

  (while (<= index len)
    (setq ch1 (substr str index 1)
	  ch2 (substr str index 2)
	  ch3 (substr str index 3)
	  ch4 (substr str index 4)
	  ch5 (substr str index 5)
	  ch6 (substr str index 6)
	  ch7 (substr str index 7)
    )
    (if	(and (not (wcmatch ch1 khongphainguyenam))
	     (setq found (function_name ch1 ch2 ch3 ch4 ch5 ch6 ch7))
	)
      (setq curchar (cdr found)
	    next    (strlen (car found))
      )
      (setq curchar ch1
	    next 1
      )
    )
    (setq kq	(strcat kq curchar)
	  index	(+ index next)
    )
  )
  kq
)

(defun str_count (sub str / inc len kq)
  (setq	len (strlen sub)
	inc 0
	kq  0
  )
  (while (setq inc (vl-string-search sub str inc))
    (setq inc (+ inc len)
	  kq  (1+ kq)
    )
  )
  kq
)

(defun unicode_consum (str)
  (* 7 (str_count "\\U+" str))
)

(defun tcvn_consum (str)
  (str_count
    "*"
    (vl-string-translate
      "¸µ¶·¹¨¾Æ»¼½©ÊÇÈÉËÐÌÎÏÑªÕÒÓÔÖÝ×ØÜÞãßáâä«èåæçé¬íêëìîóïñòô­øõö÷ùýúûüþ®¡¢£¤¥¦§"
      "**************************************************************************"
      str
    )
  )
)

(defun vni_consum (str / tmplst)
  (+
    (str_count
      "*"
      (vl-string-translate
	"íìæóòôöîñÍÌÆÓÒÔÖÎÑ"
	"******************"
	str
      )
    )
;;; if toned character right before 
    (*
      2
      (apply
	'+
	(mapcar
	  '*
	  (cdr
	    (mapcar
	      '(lambda (x)
		 (if
		   (wcmatch
		     x
		     "á,Á,à,À,â,Â,ä,Ä,ã,Ã,å,Å,é,É,è,È,ê,Ê,ë,Ë,ï,Ï,õ,Õ,ø,Ø,ú,Ú,ù,Ù,û,Û,ü,Ü"
		   )
		    1
		    0
		 )
	       )
	      (setq tmplst (mapcar 'chr (vl-string->list str)))
	    )
	  )
	  (mapcar
	    '(lambda (x)
	       (if
		 (wcmatch
		   x
		   "e,y,u,i,o,a,E,Y,U,I,O,A,í,ì,æ,ó,ò,ô,ö,î,ñ,Í,Ì,Æ,Ó,Ò,Ô,Ö,Î,Ñ"
		 )
		  1
		  0
	       )
	     )
	    tmplst
	  )
	)
      )
    )
  )
)

(defun xuoc_consum (str)
  (* 2 (str_count "/" str))
)

(defun DetectFont
       (str / curconsum foundfont maxconsum fontname fun_name)

;;; shorten the string if it is too long
  (if (> (strlen str) Max_Check_Detect_Font)
    (setq str (substr str 1 Max_Check_Detect_Font))
  )

  (setq
    maxconsum -1
  )

  (foreach fontname RealFontNameList
    (setq fun_name  (call (strcat fontname "_consum"))
	  curconsum (fun_name str)
    )
    (if	(> curconsum maxconsum)
      (setq maxconsum curconsum
	    foundfont fontname
      )
    )
  )
  ;; if enough to determine
  (if (> maxconsum 3)
    foundfont
    nil
  )
)

(defun TranslateEntity (ent / tt gt detected_font lstfrom to)
  (setq
    tt		  (entget ent)
    gt		  (cdr (assoc 1 tt))
    detected_font (if ForceFromFontName
		    ForceFromFontName
		    (DetectFont gt)
		  )
  )

;;; if can recorgnize source font then modify  
  (if (and detected_font (/= detected_font ForceToFontName))
    (progn
      (call (strcat "(setq change_count_"  detected_font
		    " (1+ change_count_"   detected_font
		    "))"
		   )
      )
      (setq
	lahoathuong (wcmatch ForceToFontName "hoa,thuong")
	gt	    (TranslateString
		      gt
		      detected_font
		      (if lahoathuong
			(strcat detected_font ForceToFontName)
			ForceToFontName
		      )
		    )
      )
      (if lahoathuong
	(setq gt (strcase gt (= ForceToFontName "thuong")))
      )
      (entmod (subst (cons 1 gt) (assoc 1 tt) tt))
      (entupd ent)
;;; return nil if success
      nil
    )
;;; return ent if cannot detect
    ent
  )
)

(defun Dummy (fontname	   fontrealname	/	     ff
	      ss	   starttime	endtime	     duration
	      remainentities		maxcount     popularfont
	      oldfont
	     )
  (setq ForceToFontName fontname)
  (prompt (strcat "\nChuyen doi ma font sang " fontrealname))
  (prompt "\nHay cho cac text")
  (setq ss (ssget '((0 . "*TEXT"))))

  (setq starttime (getvar "MilliSecs"))

  (foreach ff RealFontNameList
    (call (strcat "(setq change_count_" ff " 0)"))
  )

  (setq	remainentities
	 (vl-remove-if
	   'null
	   (mapcar 'TranslateEntity
		   (vl-remove-if
		     'listp
		     (mapcar 'cadr (ssnamex ss))
		   )
	   )
	 )
  )

;;; -- If there are some entities that cannot be recognized then proccess
  (if remainentities
    (progn
      (setq maxcount -1)
      (foreach ff RealFontNameList
	(call (strcat "(setq tmp change_count_" ff ")"))
	(if (> tmp maxcount)
	  (setq
	    maxcount tmp
	    popularfont	ff
	  )
	)
      )
      (setq
	oldfont		  ForceFromFontName
	ForceFromFontName popularfont
      )
      (mapcar 'TranslateEntity remainentities)
      (setq ForceFromFontName oldfont)
    )
  )

  (setq	endtime	 (getvar "MilliSecs")
	duration (- endtime starttime)
  )
  (princ
    (strcat "\nThoi gian chuyen font: " (itoa duration) "ms")
  )
  (princ)
)

(defun c:chuyendoifont (/ ff taplenh)
  (vl-load-com)
  (princ "\n------------------------------------")
  (princ "\nPhan mem chuyen doi font.")
  (initdata)

  (setq
    fontelement	(mapcar	'(lambda (x) (list (substr x 1 1) x x))
			FontNameList
		)
    fontelement	(append	fontelement
			(list (list "+" "hoa" "chu hoa")
			      (list "-" "thuong" "chu thuong")
			)
		)
  )

  (foreach ff fontelement
    (progn
      (princ (strcat "\nDung lenh cf"
		     (car ff)
		     " de chuyen font sang "
		     (caddr ff)
	     )
      )
      (call (strcat "(defun "
		    "c:cf"
		    (car ff)
		    "() (Dummy \""
		    (cadr ff)
		    "\"\""
		    (caddr ff)
		    "\"))"
	    )
      )

    )
  )

  (princ "\n------------------------------------")
  (princ)
)

(c:chuyendoifont)