;; Copyright (c) 2026 Kirk Rader

(load "cps-fibonacci.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage example for cps-fibonacci
;;
;; Expected:
;;
;;     (0 1 1 2 3 5 8 13 21 34)
;;
(define (cps-fibonacci-example domain continue)
  (letrec ((example (lambda (d0 r0 cont)
                      (if (pair? d0)
                          (cps
                           cdr
                           d0
                           (lambda (d1)
                             (cps-fibonacci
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

(cps-fibonacci-example '(0 1 2 3 4 5 6 7 8 9)
                       (lambda (result)
                         (display result)
                         (newline)))
