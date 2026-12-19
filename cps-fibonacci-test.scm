;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "cps-fibonacci.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for cps-fibonacci
;;
(define (cps-fibonacci-test domain continue)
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

(dynamic-wind
  (lambda ()
    (test-begin "cps-fibonacci-test" 2))
  (lambda ()
    (test-error
     'bad-argument
     #t
     (cps-fibonacci
      'a
      (lambda (x)
        (test-assert 'bad-argument-exception-expected #f))))
    (cps-fibonacci-test
     '(-1 0 1 2 3 4 5 6 7 8 9)
     (lambda (result)
       (test-equal 'result
         result
         '(0 0 1 1 2 3 5 8 13 21 34)))))
  (lambda ()
    (test-end)))
