;; Copyright (c) 2026 Kirk Rader

(load "libraries/unit-testing/unit-testing.scm")

(import (scheme base) unit-testing)

(define-record-type example
  (make-example foo bar)
  example?
  (foo example-foo set-example-foo!)
  (bar example-bar))

(call-with-values

    (lambda ()

      (format-test-suite

       "example unit tests"

       (test-case "make-example"
                  (lambda (example)
                    (call/cc
                     (lambda (return)
                       (unless (example? example)
                         (return #f "example? returned #f"))
                       (unless (eqv? (example-foo example) 'baz)
                         (return #f "expected example-foo to be 'baz"))
                       (unless (eqv? (example-bar example) 'waka)
                         (return #f "expected example-bar to be 'waka"))
                       (values #t "success"))))
                  make-example
                  'baz
                  'waka)

       (test-case "example-foo-set!"
                  (expected eqv? 'hoo)
                  (lambda ()
                    (let ((example (make-example 'baz 'waka)))
                      (set-example-foo! example 'hoo)
                      (example-foo example))))

       (test-case "example-bar-set!"
                  (lambda (exception)
                    (call/cc
                     (lambda (return)
                       (if (error-object? exception)
                           (values #t "success")
                           (values #f "error-object expected")))))
                  (lambda ()
                    (let ((example (make-example 'baz 'waka)))
                      (set-example-bar! example 'hoo)
                      (example-bar example))))))
  
  (lambda (successes failures exceptions results table)

    (display table)
    (newline)))
