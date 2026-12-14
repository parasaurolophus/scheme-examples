;; Copyright (c) 2026 Kirk Rader

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;Tail-recursive fibonacci
;;
;; fibonacci(n) = fib(n, 0, 1)
;;
;;                         /‾ a0,                       if x < 1
;; where fib(x, a0, a1) = {   a1,                       if x = 1
;;                         \_ fib(x - 1, a1, a0 + a1),  otherwise
;;
(define (fibonacci n)
  (let fib ((x n)
            (a0 0)
            (a1 1))
    (cond ((< x 1)
           a0)
          ((= x 1)
           a1)
          (else
           (fib (- x 1) a1 (+ a0 a1))))))
