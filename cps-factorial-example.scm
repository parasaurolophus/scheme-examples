;; Copyright (c) 2026 Kirk Rader

(load "cps-factorial.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage example for cps-factorial
;;
;; Expected:
;;
;;     (1 1 2 6 24 120 720 5040 40320 362880)
;;
(define (cps-factorial-example domain continue)
  (letrec ((example (lambda (d0 r0 cont)
                      (if (pair? d0)
                          (cps
                           cdr
                           d0
                           (lambda (d1)
                             (cps-factorial
                              (car d0)
                              (lambda (x)
                                (cps
                                 cons
                                 x
                                 r0
                                 (lambda (r1)
                                   (example d1 r1 cont)))))))
                          (cont (reverse r0))))))
    (example domain '() continue)))

(cps-factorial-example '(0 1 2 3 4 5 6 7 8 9)
                       (lambda (result)
                         (display result)
                         (newline)))
