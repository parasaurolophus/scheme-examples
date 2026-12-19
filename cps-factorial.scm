;; Copyright (c) 2026 Kirk Rader

(load "cps.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Continuation Passing Style version of factorial
;;
;; Same algorithm as ./factorial.scm, but in CPS.
;;
;; cps-factorial(n, c) = f(n, 1, c)
;;
;;                       /‾ c(a₀),                                           if x₀ < 2
;; where f(x₀, a₀, c) = {
;;                       \_ cps-(x₀, 1, λx₁.cps*(x₀, a₀, λa₁.f(x₁, a₁, c))), otherwise
;;
;; asuming cps- and cps* are the CPS subtraction and multiplication functions.
;;
(define (cps-factorial n continue)
  (letrec ((f (lambda (x0 a0 cont)
                (if (< x0 2)
                    (cont a0)
                    (cps - x0 1
                         (lambda (x1)
                           (cps * x0 a0
                                (lambda (a1)
                                  (f x1 a1 cont))))))))
           (sanitize (lambda (x0 cont)
                       (cps inexact->exact x0
                            (lambda (x1)
                              (cps round x1 cont))))))
    (sanitize n (lambda (x) (f x 1 continue)))))
