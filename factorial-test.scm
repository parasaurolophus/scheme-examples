;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "factorial.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for factorial
;;
(dynamic-wind
  (lambda ()
    (test-begin "factorial-test" 3))
  (lambda ()
    (test-error 'bad-argument #t (factorial 'a))
    (test-eqv 'inexact (factorial (+ 2 (sqrt 2))) 6)
    (test-equal 'exact (map factorial '(-1 0 1 2 3 4 5 6 7 8 9))
      '(1 1 1 2 6 24 120 720 5040 40320 362880)))
  (lambda ()
    (test-end)))
