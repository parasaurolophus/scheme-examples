;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "tail-recursion.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for tail-recursive functions
;;
(dynamic-wind

    (lambda ()
      (test-begin "tail-recursion-tests" 15))

    (lambda ()

      ;; Unit tests for factorial
      (test-error 'bad-argument #t (factorial 'a))
      (test-eqv 'inexact (factorial (+ 2 (sqrt 2))) 6)
      (test-equal 'exact (map factorial '(-1 0 1 2 3 4 5 6 7 8 9))
                  '(1 1 1 2 6 24 120 720 5040 40320 362880))

      ;; Unit tests for fibonacci
      (test-error 'bad-argument #t (fibonacci 'a))
      (let loop ((n -1)
                 (expected '(0 0 1 1 2 3 5 8 13 21 34)))
        (cond ((pair? expected)
               (test-eqv 'result (fibonacci n) (car expected))
               (loop (+ n 1) (cdr expected))))))

    (lambda ()
      (test-end)))
