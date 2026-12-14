;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "factorial.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for factorial
;;
(dynamic-wind
  (lambda ()
    (test-begin "factorial" 10))
  (lambda ()
    (let loop ((n 0)
               (expected '(1 1 2 6 24 120 720 5040 40320 362880)))
      (cond ((pair? expected)
             (test-eqv (factorial n) (car expected))
             (loop (+ n 1) (cdr expected))))))
  (lambda ()
    (test-end)))
