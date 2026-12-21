;; Copyright (c) 2026 Kirk Rader

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Invoke any procedure in Continuationn Passing Style
;;
;; For example:
;;
;;     (cps + 1 2 3 (lambda (x) x))
;;
;; expands to:
;;
;;     ((lambda (x) x) (+ 1 2 3))
;;
;; and:
;;
;;     (cps + 1 2 (lambda (s) (cps + s 3 (lambda (x) x))))
;;
;; expands to:
;;
;;     ((lambda (s)
;;         ((lambda (x) x)
;;             (+ s 3)))
;;         (+ 1 2))
;;
;; Note that tail-call optimization means that, in Scheme, CPS is not
;; intrinsically subject to stack overflow issues but care must be
;; in designing programs in this style (though there are rarely
;; compelling reasons to do so at the application level).
(define-syntax cps
  (syntax-rules ()
    ((_ procedure continue)
     (continue (procedure)))
    ((_ procedure expression ... continue)
     (continue (procedure expression ...)))))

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
