;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "cps.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit test for cps macro
(dynamic-wind
  (lambda ()
    (test-begin "cps-test" 1))
  (lambda ()
    (cps + 1 2 (lambda (sum)
                 (test-eqv sum 3))))
  (lambda ()
    (test-end)))
