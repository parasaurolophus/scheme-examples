;; Copyright (c) 2027 Kirk Rader

(load "libraries/concurrency.scm")
(load "libraries/unit-testing.scm")

(import (scheme base)
        concurrency
        unit-testing)

(define (finite-loop label n value)
  ((task-yield))
  (cond ((> n 0)
         (finite-loop label (- n 1) value))
        (else
         value)))

(define (infinite-loop)
  ((task-yield))
  (infinite-loop))

(call-with-values

    (lambda ()

      (format-test-suite

       "concurrency"

       (test-case

        "concurrent-or"

        (expected eqv? 42)

        (lambda ()
          (concurrent-or
           (finite-loop 'a 4 #f)
           (infinite-loop)
           (finite-loop 'b 6 42))))))

  (lambda (successes failures exceptions results table)
    (display table)
    (newline)))
