; | takes 2 microseconds to print.
; - takes 3 microseconds to print.
; F takes 5 microseconds to print.
; 7 takes 7 microseconds to print.
; L takes 11 microseconds to print.
; J takes 13 microseconds to print.

; # is an obstruction; no traces can pass through this tile.
; . is a damaged trace. A trace clearly was supposed to be here, but you can't tell what shape it needs to be.
; | is a vertical trace. It connects to the tiles above and below it.
; - is a horizontal trace. It connects to its left and right.
; The last four types of tiles are all corner-shaped traces:
; F connects to the tile below it and the tile to the right.
; 7 connects to the tile below it and the tile to the left.
; L connects to the tile above it and the tile to the right.
; J connects to the tile above it and the tile to the left.

(defstruct (coord (:constructor make-coord (x y)))
  (x 0 :type integer)
  (y 0 :type integer))

(defparameter *m* (make-hash-table :test 'equalp))

(maphash (lambda (key value)
	(format t "~a => ~a~%" key value)
	   ) *m*)

(defun eval-coord (x y)
  (+ 1 y (* x 1000))
  )

(defun print-cost (ch)
  (case ch
    (#\| 2)
    (#\- 3)
    (#\F 5)
    (#\7 7)
    (#\L 11)
    (#\J 13)
    (otherwise 0)
    )
  )

(defun print-grid (hash )
  (loop for key being the hash-keys of hash
	maximize (coord-x key) into max-x
	maximize (coord-y key) into max-y
	finally
	(loop for y from 0 to max-y
	      do (loop for x from 0 to max-x
		       do (write-char 
			    (gethash (make-coord x y) hash #\. )
			    )
		       )
	      (terpri)
	      )
	)
  )

; handle some seen bs
(defun resolve-cell (hash key value)
  (let ((x (coord-x key))
        (y (coord-y key)))
    (cond
      ((char= value #\#)
       ;; Resolve #
       )
      ((char= value #\.)
       ;; Resolve .
       ))))

; (multiple-value-bind (value found)
;     (gethash (make-coord 0 0) *m*)
;   (format t "Value: ~s Found: ~s~%" value found))

(defun parse-input (path)
  (with-open-file (stream path)
    (loop for line = (read-line stream nil)
	  for i from 0
	  while line
	  do (loop for ch across line
		for j from 0
		do (setf (gethash (make-coord j i) *m*)ch)
		   )
	  )
	  )
	)

(defun fix-grid (hash)
  (loop for key being the hash-keys of hash
	maximize (coord-x key) into max-x
	maximize (coord-y key) into max-y
	finally 

	(loop for key being the hash-keys of hash
	using (hash-value value)
	for x = (coord-x key)
	for y = (coord-y key)
	do (cond
	; getting corners
	  ((and (zerop x) (zerop y) ) (setf (gethash key hash) #\F))
	  ((and (= x max-x) (zerop y) ) (setf (gethash key hash) #\7))
	  ((and (zerop x) (= y max-y) ) (setf (gethash key hash) #\L))
	  ((and (= x max-x) (= y max-y) ) (setf (gethash key hash) #\J))
	  )
	)
	)
  )

(defun eval-input (hash)
  (loop for key being the hash-keys of hash
	using (hash-value value)
	for x = (coord-x key)
	for y = (coord-y key)
	for cost = (print-cost value)
	sum (* cost (eval-coord x y))
	)
  )

(parse-input "sample2.txt")

(fix-grid *m*)

(print-grid *m*)
(print(eval-input *m*))
; (print(gethash (make-coord 0 0) *m*))
