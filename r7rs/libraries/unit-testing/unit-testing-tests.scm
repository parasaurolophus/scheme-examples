;; Copyright (c) 2026 Kirk Rader

(load "unit-testing.scm")
(import (scheme base) unit-testing)

(call-with-values

    (lambda ()

      (format-test-suite

       "unit-testing-test"

       (test-case "success" (expected < 100) (lambda () 42))

       (test-case "exception"
                  (expected equal? "deliberate")
                  (lambda () (raise "deliberate")))

       (test-case "fail" true? (lambda () #f))))
  
  (lambda (successes failures exceptions results table)

    (display table)
    (newline)
    
    (unless (= successes 2)
      (error (string-append
              "expected 2 successful test, got "
              (number->string successes))))
    
    (unless (= failures 1)
      (error (string-append
              "expected 1 failed test, got "
              (number->string failures))))
    
    (unless (= exceptions 1)
      (error (string-append
              "expected 1 exception, got "
              (number->string exceptions))))))
