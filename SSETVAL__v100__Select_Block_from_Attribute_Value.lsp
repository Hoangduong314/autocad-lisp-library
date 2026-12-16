
;; 
;; http://cadxp.com/index.php?/topic/37573-faire-une-selection-dun-bloc-en-fonction-de-deux-de-ses-attributs/page__pid__207342#entry207342 
;; 
;; Routine by VDH-Bruno                                    le: 28/05/2013
;; ======================================================================
;; Sélection des références de bloc en fonction des étiquettes d'attribut
;; et de leurs valeurs spécifiques 

;; 
;; Micro-Traduction French ---> US/English 
;;


(defun c:ssEtVal (/ lstTagAtt tagAtt doc ss1 ss2 inclu-p inputval)
  (vl-load-com)
  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object))
        ss2 (ssadd)
  )

  ;; liste les noms des définition d'attribut de la table des blocs
  (vlax-for b (vla-get-Blocks doc)
    (if (and (= (vla-get-IsLayout B) :vlax-false)
             (= (vla-get-IsXref B) :vlax-false)
             (not (wcmatch (vla-get-Name B) "*|*"))
        )
      (vlax-for o b
        (and (= (vla-get-ObjectName o) "AcDbAttributeDefinition")
             (not (member (setq tagAtt (vla-get-TagString o)) lstTagAtt))
             (setq lstTagAtt (cons tagAtt lstTagAtt))
        )
      )
    )
  )

  ;; Affiche la liste dans une zone de liste pour un choix multiples
  (setq
    lstTagAtt (listbox 

;;                "Etiquettes des définitions d'attributs "
;;                "Sélectionnez les étiquettes à filtrer..." 

                  "Attribute Fields/Columns "
                  "Select the Attribute Fields/Columns to Filter ... " 

                (mapcar 'cons (setq lstTagAtt (vl-sort lstTagAtt '<)) lstTagAtt)
                2
              )
  )

  ;; Valeurs à associer aux étiquettes correspondantes
  (defun inputval (l)
    (if l
      (cons
        (cons
          (car l) 

;;          (getstring (strcat "Valeur à rechercher pour l'étiquette "    (car l) ": ") 
            (getstring (strcat "Value to search for the Fields/Columns "  (car l) ": ") 

          )
        )
        (inputval (cdr l))
      )
    )
  )

  (cond
    ((setq lstTagAtt (inputval lstTagAtt))

     ;; Définition de la zone de sélection 

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;     (princ "\nSélectionnez les blocs ou <tout>: " ) 
       (princ "\nSelect the Blocks or <all> : "      ) 

     (or (ssget (list '(0 . "INSERT") '(66 . 1)))
         (ssget "_X" (list '(0 . "INSERT") '(66 . 1)))
     )

     ;; Prédicat d'inclusion d'une liste l1 dans une autre liste l2
     (defun inclu-p (l1 l2)
       (cond ((null l1) t)
             ((member (car l1) l2) (inclu-p (cdr l1) l2))
             (t nil)
       )
     )

     ;; Filtrage de la sélection
     (vlax-for b (setq ss1 (vla-get-ActiveSelectionSet doc))
       ;; vérifie que les critères de filtres liste (Tag .Val) sont compris dans le bloc
       (if (inclu-p
             lstTagAtt
             ;; Liste les couples (Tag .Val) de la référence de bloc   
             (mapcar
               '(lambda (x) (cons (vla-get-TagString x) (vla-get-TextString x)))
               (vlax-invoke b 'GetAttributes)
             )
           )
         (ssadd (vlax-vla-object->ename B) ss2)
       )
     )
     (vla-delete ss1)
     (sssetfirst nil ss2)
    )
  )
  (princ)
)


;;;;;;;;;;;;;;; 
;; Les routines associés à charger avant la fonction principale
;;;;;;;;;;;;;;; 

;;============================================================================;;

;; STR2LST
;; Transforme un chaine avec séparateur en liste de chaines
;;
;; Arguments
;; str : la chaine à transformer en liste
;; sep : le séparateur

;;
;; Exemples
;; (str2lst "a b c" " ") -> ("a" "b" "c")
;; (str2lst "1,2,3" ",") -> ("1" "2" "3")
;; (mapcar 'read (str2lst "1,2,3" ",")) -> (1 2 3)

(defun str2lst (str sep / pos)
  (if (setq pos (vl-string-search sep str))
    (cons (substr str 1 pos)
          (str2lst (substr str (+ (strlen sep) pos 1)) sep)
    )
    (list str)
  )
)

 
;; ListBox par GC 
;; Boite de dialogue permettant un ou plusieurs choix dans une liste
;;
;; Arguments
;; title : le titre de la boite de dialogue (chaîne)
;; msg ; message (chaîne), "" ou nil pour aucun
;; keylab : une liste d'association du type ((key1 . label1) (key2 . label2) ...)
;; flag : 0 = liste déroulante
;;        1 = liste choix unique
;;        2 = liste choix multipes
;;
;; Retour : la clé de l'option (flag = 0 ou 1) ou la liste des clés des options (flag = 2)
;;
;; Exemple d'utilisation
;; (listbox "Présentation" "Choisir une présentation" (mapcar 'cons (layoutlist) (layoutlist)) 1)
 
 
(defun ListBox (title msg keylab flag / tmp file dcl_id choice)
  (setq        tmp  (vl-filename-mktemp "tmp.dcl")
                    file (open tmp "w")
  )
  (write-line
    (strcat "ListBox:dialog{label=\"" title "\";")
    file
  )
  (if (and msg (/= msg ""))
    (write-line (strcat ":text{label=\"" msg "\";}") file)
  )
  (write-line
    (cond
      ((= 0 flag) "spacer;:popup_list{key=\"lst\";")
      ((= 1 flag) "spacer;:list_box{key=\"lst\";")
      (T "spacer;:list_box{key=\"lst\";multiple_select=true;")
    )
    file
  )
  (write-line "}spacer;ok_cancel;}" file)
  (close file)
  (setq dcl_id (load_dialog tmp))
  (if (not (new_dialog "ListBox" dcl_id))
    (exit)
  )
  (start_list "lst")
  (mapcar 'add_list (mapcar 'cdr keylab))
  (end_list)
  (action_tile
    "accept"
    "(or (= (get_tile \"lst\") \"\")
    (if (= 2 flag) (progn
    (foreach n (str2lst (get_tile \"lst\") \" \")
    (setq choice (cons (nth (atoi n) (mapcar 'car keylab)) choice)))
    (setq choice (reverse choice)))
    (setq choice (nth (atoi (get_tile \"lst\")) (mapcar 'car keylab)))))
    (done_dialog)"
  )
  (start_dialog)
  (unload_dialog dcl_id)
  (vl-file-delete tmp)
  choice
) 

