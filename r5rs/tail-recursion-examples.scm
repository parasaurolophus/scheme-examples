;; Copyright (c) 2026 Kirk Rader

(load "tail-recursion.scm")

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
(newline)
(display "factorial")
(newline)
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

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage examples for fibonacci
;;
;; Expected output:
;;
;;     fibonacci(0) = 0
;;     fibonacci(1) = 1
;;     fibonacci(2) = 1
;;     fibonacci(3) = 2
;;     fibonacci(4) = 3
;;     fibonacci(5) = 5
;;     fibonacci(6) = 8
;;     fibonacci(7) = 13
;;     fibonacci(8) = 21
;;     fibonacci(9) = 34
;;     (0 1 1 2 3 5 8 13 21 34)
;;
(newline)
(display "fibonacci")
(newline)
(display
 (let loop ((n 0)
            (result '()))
   (if (< n 10)
       (let ((r (fibonacci n)))
         (display "fibonacci(")
         (display n)
         (display ") = ")
         (display r)
         (newline)
         (loop (+ n 1) (append result (list r))))
       result)))
(newline)
