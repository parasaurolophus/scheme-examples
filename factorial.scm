;; Copyright (c) 2026 Kirk Rader

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;Tail-recursive factorial
;;
;; n! = f(n, 1)
;;                   
;;                  /‾ a,                if x < 2
;; where f(x, a) = {
;;                  \_ f(x - 1, x * a),  otherwise
;;                    
(define (factorial n)
  (let f ((x (floor (inexact->exact n)))
          (a 1))
    (if (< x 2)
        a
        (f (- x 1) (* x a)))))
