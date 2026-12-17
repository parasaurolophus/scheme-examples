;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "fibonacci.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for fibonacci
;;
(dynamic-wind
  (lambda ()
    (test-begin "fibonacci" 12))
  (lambda ()
    (guard (exn (else (test-assert #t)))
      (fibonacci 'a)
      (test-assert #f))
    (test-eqv (fibonacci -1) 0)
    (let loop ((n 0)
               (expected '(0 1 1 2 3 5 8 13 21 34)))
      (cond ((pair? expected)
             (test-eqv (fibonacci n) (car expected))
             (loop (+ n 1) (cdr expected))))))
  (lambda ()
    (test-end)))
