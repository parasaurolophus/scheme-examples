;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "cps-factorial.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for cps-factorial
;;
(define (cps-factorial-test domain continue)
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

(dynamic-wind
  (lambda ()
    (test-begin "cps-factorial-test" 3))
  (lambda ()
    (test-error
     'bad-argument
     #t
     (cps-factorial
      'a
      (lambda (x)
        (test-assert 'bad-argument-exception-expected #f))))
    (cps sqrt 2
         (lambda (x)
           (cps + x 2
                (lambda (y)
                  (cps-factorial
                   y
                   (lambda (z)
                     (test-eqv 'inexact z 6)))))))
    (cps-factorial-test
     '(-1 0 1 2 3 4 5 6 7 8 9)
     (lambda (result)
       (test-equal 'result
         result
         '(1 1 1 2 6 24 120 720 5040 40320 362880)))))
  (lambda ()
    (test-end)))
