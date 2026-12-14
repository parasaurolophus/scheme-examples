;; Copyright (c) 2026 Kirk Rader

(load "factorial.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage examples for factorial
;;
;; Expected output:
;;
;;     0! = 1
;;     1! = 1
;;     2! = 2
;;     3! = 6
;;     4! = 24
;;     5! = 120
;;     6! = 720
;;     7! = 5040
;;     8! = 40320
;;     9! = 362880
;;     (1 1 2 6 24 120 720 5040 40320 362880)
;;
(display
 (let loop ((n 0)
            (result '()))
   (if (< n 10)
       (let ((r (factorial n)))
         (display n)
         (display "! = ")
         (display r)
         (newline)
         (loop (+ n 1) (append result (list r))))
       result)))

(newline)
