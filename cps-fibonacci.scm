;; Copyright (c) 2026 Kirk Rader

(load "cps.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Continuation Passing Style version of fibonacci function
;;
;; Same algorithm as ./fibonacci.scm, but in CPS.
;;
(define (cps-fibonacci n continue)
  (letrec ((fib (lambda (x0 a0 b0 cont)
                  (cond ((< x0 1)
                         (cont a0))
                        ((= x0 1)
                         (cont b0))
                        (else
                         (cps - x0 1
                              (lambda (x1)
                                (cps + a0 b0
                                     (lambda (a1)
                                       (fib x1 b0 a1 cont))))))))))
    (fib n 0 1 continue)))
