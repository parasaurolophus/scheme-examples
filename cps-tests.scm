;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "cps.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for cps, cps-factorial, cps-fibonacci
;;
(dynamic-wind

    (lambda ()
      (test-begin "cps-tests" 6))

    (lambda ()

      ;; Unit tests for cps
      (cps + 1 2 (lambda (sum)
                   (test-eqv sum 3)))

      ;; Unit tests for cps-factorial
      (let ((cps-factorial-test (lambda (domain continue)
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
                                    (example domain '() continue)))))
        (test-error
         'cps-factorial-bad-argument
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
           (test-equal 'cps-factorial-result
                       '(1 1 1 2 6 24 120 720 5040 40320 362880)
                       result))))

      ;; Unit tests for cps-fibonacci
      (let ((cps-fibonacci-test (lambda (domain continue)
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
                                    (example domain '() continue)))))
        (test-error
         'cps-fibonacci-bad-argument
         #t
         (cps-fibonacci
          'a
          (lambda (x)
            (test-assert 'bad-argument-exception-expected #f))))
        (cps-fibonacci-test
         '(-1 0 1 2 3 4 5 6 7 8 9)
         (lambda (result)
           (test-equal 'cps-fibonacci-result
                       '(0 0 1 1 2 3 5 8 13 21 34)
                       result)))))

    (lambda ()
      (test-end)))
