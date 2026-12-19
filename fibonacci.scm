;; Copyright (c) 2026 Kirk Rader

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;Tail-recursive fibonacci
;;
;; fibonacci(n) = fib(n, 0, 1)
;;
;;                         /‾ a₀,                       if x < 1
;; where fib(x, a₀, a₁) = {   a₁,                       if x < 2
;;                         \_ fib(x - 1, a₁, a₀ + a₁),  otherwise
;;
(define (fibonacci n)
  (let fib ((x n)
            (a0 0)
            (a1 1))
    (cond ((< x 1)
           a0)
          ((< x 2)
           a1)
          (else
           (fib (- x 1) a1 (+ a0 a1))))))
