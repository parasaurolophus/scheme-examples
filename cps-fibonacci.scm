;; Copyright (c) 2026 Kirk Rader

(load "cps.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Continuation Passing Style version of fibonacci function
;;
;; Same algorithm as ./fibonacci.scm, but in CPS.
;;
;; cps-fibonacci(n, c) = fib(n, 0, 1, c)
;;
;;                             /‾ c(a₀),                                                 if x₀ < 1
;; where fib(x₀, a₀, a₁, c) = {   c(a₁),                                                 if x₀ < 2
;;                             \_ cps-(x₀, 1, λx₁.cps+(a₀, a₁, λa₂.fib(x₁, a₁, a₂, c))), otherwise
;;
;; assuming that cps- and cps+ are the CPS subtraction and addition functions.
;;
(define (cps-fibonacci n continue)
  (letrec ((fib (lambda (x0 a0 a1 cont)
                  (cond ((< x0 1)
                         (cont a0))
                        ((< x0 2)
                         (cont a1))
                        (else
                         (cps - x0 1
                              (lambda (x1)
                                (cps + a0 a1
                                     (lambda (a2)
                                       (fib x1 a1 a2 cont))))))))))
    (fib n 0 1 continue)))
