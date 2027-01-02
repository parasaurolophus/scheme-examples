;; Copyright (c) 2027 Kirk Rader

(load "libraries/dynamic-binding.scm")
(load "libraries/unit-testing.scm")

(import (scheme base) dynamic-binding unit-testing)

;; Unit tests for dynamic-let

(define foo 'hoo1)
(define bar 'hoo2)
(define baz 'hoo3)

(define (mutate-foo new-value)
  (call/cc
   (lambda (return)
       (set! foo new-value)
       (call/cc (lambda (resume) (return resume)))
       foo)))

(call-with-values

    (lambda ()

      (format-test-suite

       "dynamic-binding"

       (test-case "foo before"
                  (expected eqv? 'hoo1)
                  (lambda () foo))

       (test-case "bar before"
                  (expected eqv? 'hoo2)
                  (lambda () bar))

       (test-case "baz before"
                  (expected eqv? 'hoo3)
                  (lambda () baz))

       (define resumed #f)

       (dynamic-let ((foo 'hoo4)
                     (bar 'hoo5)
                     (baz 'hoo6))

                    (test-case "foo during"
                               (expected eqv? 'hoo4)
                               (lambda () foo))

                    (test-case "bar during"
                               (expected eqv? 'hoo5)
                               (lambda () bar))

                    (test-case "baz during"
                               (expected eqv? 'hoo6)
                               (lambda () baz))

                    (set! resumed (mutate-foo 'hoo7))

                    (test-case "foo mutated during"
                               (expected eqv? 'hoo7)
                               (lambda () foo)))

       (if (procedure? resumed)
           (resumed #f)
           (test-case "foo resumed"
                      (expected eqv? 'hoo7)
                      (lambda () resumed)))

       (test-case "foo after"
                  (expected eqv? 'hoo1)
                  (lambda () foo))

       (test-case "bar after"
                  (expected eqv? 'hoo2)
                  (lambda () bar))

       (test-case "baz after"
                  (expected eqv? 'hoo3)
                  (lambda () baz))))

  (lambda (successes failures exceptions results table)
    (display table)
    (newline)))
