;; Copyright (c) 2026 Kirk Rader

(load "cps.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Continuation Passing Style version of factorial
;;
;; Same algorithm as ./factorial.scm, but in CPS.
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
