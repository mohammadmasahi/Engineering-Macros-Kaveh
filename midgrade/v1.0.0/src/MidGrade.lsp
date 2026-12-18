; MID3D and MIDSET interpolate AutoCAD points in WCS.

(defun mg:coincident (a b)
  (<= (distance a b) 0.0000000001))

(defun mg:lerp (a b f)
  (mapcar '(lambda (x y) (+ x (* f (- y x)))) a b))

(defun mg:inside (a b k n)
  (mg:lerp a b (/ (float k) (1+ n))))

(defun mg:less (a b)
  (cond ((null a) nil)
        ((< (car a) (car b)) T)
        ((> (car a) (car b)) nil)
        (T (mg:less (cdr a) (cdr b)))))

(defun mg:points (ss / i out p)
  (setq i 0.0)
  (repeat (sslength ss)
    (setq p (cdr (assoc 10 (entget (ssname ss i))))
          out (cons p out) i (1+ i)))
  (setq out (vl-sort out 'mg:less) i out)
  (while (and (cdr i) (not (equal (car i) (cadr i))))
    (setq i (cdr i)))
  (if (null (cdr i)) out))

(defun mg:overlap (sa sb / i hit)
  (setq i 0.0)
  (while (and (< i (sslength sa)) (not hit))
    (setq hit (ssmemb (ssname sa i) sb) i (1+ i)))
  hit)

(defun mg:center (pts / sx sy p n)
  (setq sx 0.0 sy 0.0 n (float (length pts)))
  (foreach p pts (setq sx (+ sx (car p)) sy (+ sy (cadr p))))
  (list (/ sx n) (/ sy n)))

(defun mg:axis (aa bb / xx yy xy pts c p x y d r)
  (setq xx 0.0 yy 0.0 xy 0.0)
  (foreach pts (list aa bb)
    (setq c (mg:center pts))
    (foreach p pts
      (setq x (- (car p) (car c)) y (- (cadr p) (cadr c))
            xx (+ xx (* x x)) yy (+ yy (* y y)) xy (+ xy (* x y)))))
  (setq d (- xx yy) r (sqrt (+ (* d d) (* 4.0 xy xy))))
  (cond ((<= r (* 0.000000000001 (+ xx yy))) '(1.0 0.0))
        ((>= d 0.0) (list 1.0 (/ (* 2.0 xy) (+ r d))))
        (T (list (/ (* 2.0 xy) (- r d)) 1.0))))

(defun mg:order (pts ax / c u v x y keys p)
  (setq c (mg:center pts) u (car ax) v (cadr ax))
  (foreach p pts
    (setq x (- (car p) (car c)) y (- (cadr p) (cadr c))
          keys (cons (cons (+ (* u x) (* v y))
                           (cons (- (* u y) (* v x)) p)) keys)))
  (mapcar 'cddr (vl-sort keys 'mg:less)))

(defun mg:auto (aa bb / n ax lefta leftb)
  (setq n (length aa))
  (if (= n 1)
    (list (list (car aa) (car bb)))
    (progn
      (setq ax (mg:axis aa bb) aa (mg:order aa ax) bb (mg:order bb ax))
      (if (= n 2)
        (mapcar 'list aa bb)
        (progn
          (repeat (fix (/ n 2))
            (setq lefta (cons (car aa) lefta) leftb (cons (car bb) leftb)
                  aa (cdr aa) bb (cdr bb)))
          (append (mg:auto lefta leftb) (mg:auto aa bb)))))))

(defun mg:polar (pts / c q p keys)
  (setq c (mg:center pts))
  (foreach p pts
    (setq q (list (car p) (cadr p))
          keys (cons (cons (if (equal q c) 0.0 (angle c q))
                           (cons (distance c q) p)) keys)))
  (mapcar 'cddr (vl-sort keys 'mg:less)))

(defun mg:rotate (pts) (append (cdr pts) (list (car pts))))

(defun mg:ring (aa bb / best cost bestcost pa pb x y)
  (setq aa (mg:polar aa) bb (mg:polar bb))
  (repeat (length bb)
    (setq pa aa pb bb cost 0.0)
    (while (and pa (or (null bestcost) (< cost bestcost)))
      (setq x (- (caar pa) (caar pb)) y (- (cadar pa) (cadar pb))
            cost (+ cost (* x x) (* y y)) pa (cdr pa) pb (cdr pb)))
    (if (or (null bestcost) (< cost bestcost))
      (setq bestcost cost best bb))
    (setq bb (mg:rotate bb)))
  (mapcar 'list aa best))

(defun mg:stations (pts / total prev p out)
  (setq total 0.0 prev (car pts) out '(0.0))
  (foreach p (cdr pts)
    (setq total (+ total (distance prev p)) prev p out (cons total out)))
  (reverse out))

(defun mg:sample (base ref / sa sb ratio pos ans f s)
  (cond
    ((null (cdr ref)) (mapcar '(lambda (p) (car ref)) base))
    ((= (length base) (length ref)) ref)
    (T
     (setq sa (mg:stations base) sb (mg:stations ref)
           ratio (/ (last sb) (last sa)))
     (foreach s sa
       (setq pos (* s ratio))
       (while (and (cddr sb) (> pos (cadr sb)))
         (setq sb (cdr sb) ref (cdr ref)))
       (setq f (/ (- pos (car sb)) (- (cadr sb) (car sb)))
             ans (cons (mg:lerp (car ref) (cadr ref) (max 0.0 (min 1.0 f))) ans)))
     (reverse ans))))

(defun mg:rows (aa bb flip / ax)
  (setq ax (mg:axis aa bb) aa (mg:order aa ax) bb (mg:order bb ax))
  (if flip (setq bb (reverse bb)))
  (mapcar 'list aa (mg:sample aa bb)))

(defun mg:mark (pt rad / d x y)
  (setq d (trans pt 0 2) x (list rad 0.0 0.0) y (list 0.0 rad 0.0))
  (grdraw (trans (mapcar '- d x) 2 1) (trans (mapcar '+ d x) 2 1) 2)
  (grdraw (trans (mapcar '- d y) 2 1) (trans (mapcar '+ d y) 2 1) 2))

(defun mg:show (pairs n / ab a b rad k active)
  (redraw)
  (setq active 0)
  (if (<= (* (float n) (length pairs)) 1500.0)
    (setq rad (/ (getvar "VIEWSIZE") 230.0)))
  (foreach ab pairs
    (setq a (car ab) b (cadr ab))
    (if (not (mg:coincident a b))
      (progn
        (setq active (1+ active))
        (grdraw (trans a 0 1) (trans b 0 1) 4)
        (if rad
          (progn
            (setq k 0)
            (repeat n (mg:mark (mg:inside a b (setq k (1+ k)) n) rad)))))))
  (prompt (strcat "\n" (itoa active) " links x " (itoa n) " = "
                  (rtos (* (float active) n) 2 0) " new POINTs."))
  (if (null rad) (prompt " Large preview: links only."))
  (if (< active (length pairs))
    (prompt (strcat " Coincident pairs skipped: " (itoa (- (length pairs) active)) "."))))

(defun mg:pickbase (msg base / en data)
  (if (and (setq en (car (entsel msg)))
           (setq data (entget en)) (= "POINT" (cdr (assoc 0 data)))
           (member (cdr (assoc 10 data)) base))
    (cdr (assoc 10 data))))

(defun mg:swap (pairs group / base p q u v)
  (setq base (mapcar 'car pairs))
  (if (and (setq p (mg:pickbase (strcat "\nPick a POINT in group " group ": ") base))
           (setq q (mg:pickbase (strcat "\nPick another POINT in group " group ": ") base))
           (not (equal p q)))
    (progn
      (setq u (cadr (nth (vl-position p base) pairs))
            v (cadr (nth (vl-position q base) pairs)))
      (mapcar '(lambda (ab)
                 (cond ((equal (car ab) p) (list p v))
                       ((equal (car ab) q) (list q u))
                       (T ab))) pairs))
    (progn (prompt "\nNo swap. Pick two different points from the indicated group.") pairs)))

(defun mg:review (aa bb n group / same pairs action done result flip)
  (setq same (= (length aa) (length bb))
        pairs (if same (mg:auto aa bb) (mg:rows aa bb nil)))
  (prompt (strcat "\nCyan links, yellow markers. Swap picks two POINTs in group " group "."))
  (while (not done)
    (mg:show pairs n)
    (if same
      (progn
        (initget "Create Lines Auto Rows Polar Flip Next Swap Quit")
        (setq action (getkword "\n[Create/Lines/Auto/Rows/Polar/Flip/Next/Swap/Quit] <Create>: ")))
      (progn
        (initget "Create Lines Flip Swap Quit")
        (setq action (getkword "\n[Create/Lines/Flip/Swap/Quit] <Create>: "))))
    (cond
      ((= action "Quit") (setq done T))
      ((= action "Auto") (setq pairs (mg:auto aa bb)))
      ((= action "Rows") (setq pairs (mg:rows aa bb nil)))
      ((= action "Polar") (setq pairs (mg:ring aa bb)))
      ((= action "Next") (setq pairs (mapcar 'list (mapcar 'car pairs)
                                              (mg:rotate (mapcar 'cadr pairs)))))
      ((= action "Flip")
       (if same
         (setq pairs (mapcar 'list (mapcar 'car pairs) (reverse (mapcar 'cadr pairs))))
         (setq flip (not flip) pairs (mg:rows aa bb flip))))
      ((= action "Swap") (setq pairs (mg:swap pairs group)))
      (T (setq result (list pairs n (= action "Lines")) done T))))
  (redraw)
  result)

(defun mg:batch ( / sa sb aa bb n same ok)
  (prompt "\nGroup A: select AutoCAD POINT objects, then press Enter.")
  (cond
    ((null (setq sa (ssget '((0 . "POINT"))))) (prompt "\nNo group A.") nil)
    ((progn (prompt "\nGroup B: select POINT objects, then press Enter.")
            (null (setq sb (ssget '((0 . "POINT")))))) (prompt "\nNo group B.") nil)
    ((mg:overlap sa sb) (prompt "\nThe same entity was selected in both groups. Reselect separate groups.") nil)
    (T
     (setq aa (mg:points sa) bb (mg:points sb))
     (if (or (/= (length aa) (sslength sa)) (/= (length bb) (sslength sb)))
       (progn (prompt "\nDuplicate XYZ within a group. Select one POINT per location.") nil)
       (progn
         (setq same (= (length aa) (length bb)) ok same)
         (prompt (strcat "\nA = " (itoa (length aa)) ", B = " (itoa (length bb)) "."))
         (if (not same)
           (progn
             (prompt "\nUnequal groups. Rows samples the shorter row by relative 3D length.")
             (prompt "\nUse only for open rows. A single reference point gives a fan.")
             (initget "Rows Quit")
             (setq ok (= "Rows" (getkword "\n[Rows/Quit] <Quit>: ")))))
         (if ok
           (progn
             (initget 6)
             (setq n (getint "\nInterior points PER link <1>: "))
             (if (null n) (setq n 1))
             (if (>= (length aa) (length bb))
               (mg:review aa bb n "A")
               (mg:review bb aa n "B")))))))))

(defun mg:single ( / a b lines)
  (initget "Line")
  (setq a (getpoint "\nFirst point or [Line] to also draw a 3D line: "))
  (if (eq (type a) 'STR)
    (setq lines T a (getpoint "\nFirst point: ")))
  (if (and a (setq b (getpoint a "\nSecond point: ")))
    (if (mg:coincident a b)
      (progn (prompt "\nThe two endpoints coincide.") nil)
      (list (list (list (trans a 1 0) (trans b 1 0))) 1 lines))))

(defun mg:emit (data)
  (if (entmake data)
    (setq mg:made (cons (entlast) mg:made))
    (setq mg:failed T)))

(defun mg:write (plan layer / ab pairs n lines a b k ctl)
  (setq pairs (car plan) n (cadr plan) lines (caddr plan) ctl (getvar "UNDOCTL"))
  (if (and (= 1 (logand ctl 1)) (= 0 (logand ctl 8)))
    (progn (command-s "_.UNDO" "_Begin") (setq mg:undo T)))
  (while (and pairs (not mg:failed))
    (setq ab (car pairs) a (car ab) b (cadr ab) pairs (cdr pairs))
    (if (not (mg:coincident a b))
      (progn
        (if lines
          (mg:emit (list '(0 . "LINE") (cons 8 layer) (cons 10 a) (cons 11 b))))
        (setq k 0)
        (while (and (< k n) (not mg:failed))
          (setq k (1+ k))
          (mg:emit (list '(0 . "POINT") (cons 8 layer) (cons 10 (mg:inside a b k n))))
          (if (not mg:failed) (setq mg:count (1+ mg:count))))))))

(defun mg:restore-snaps ()
  (if mg:os (progn (setvar "OSMODE" mg:os) (setq mg:os nil)))
  (if mg:oz (progn (setvar "OSNAPZ" mg:oz) (setq mg:oz nil))))

(defun mg:finish (rollback / en)
  (mg:restore-snaps)
  (if rollback
    (foreach en mg:made (if (entget en) (entdel en))))
  (if mg:undo (progn (command-s "_.UNDO" "_End") (setq mg:undo nil)))
  (redraw))

(defun mg:run (batch / *error* mg:os mg:oz mg:undo mg:made mg:failed mg:count layer rec plan)
  (defun *error* (msg)
    (mg:finish T)
    (if (and msg (not (wcmatch (strcase msg) "*CANCEL*,*QUIT*,*BREAK*")))
      (prompt (strcat "\nMidGrade: " msg)))
    (princ))
  (setq layer (getvar "CLAYER") rec (tblsearch "LAYER" layer) mg:count 0)
  (cond
    ((/= 0 (logand 4 (cdr (assoc 70 rec)))) (prompt "\nCurrent layer is locked. Choose an unlocked layer."))
    ((< (cdr (assoc 62 rec)) 0) (prompt "\nCurrent layer is off. Choose a visible layer."))
    (T
     (if batch
       (setq plan (mg:batch))
       (progn
         (setq mg:os (getvar "OSMODE") mg:oz (getvar "OSNAPZ"))
         (setvar "OSMODE" 9)
         (setvar "OSNAPZ" 0)
         (setq plan (mg:single))
         (mg:restore-snaps)))
     (if plan
       (progn
         (mg:write plan layer)
         (mg:finish mg:failed)
         (if mg:failed
           (prompt "\nCreation failed. New objects removed.")
           (progn
             (prompt (strcat "\nCreated " (itoa mg:count) (if (= mg:count 1) " POINT on layer " " POINTs on layer ") layer "."))
             (if (and (> mg:count 0) (<= (getvar "PDMODE") 1))
               (prompt "\nUse PTYPE and REGEN if the points are hard to see."))))))))
  (princ))

(defun c:MID3D () (mg:run nil))
(defun c:MIDSET () (mg:run T))
(princ "\nMidGrade loaded. MID3D = midpoint. MIDSET = interpolate between two POINT groups.")
(princ)
