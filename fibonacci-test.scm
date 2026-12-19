;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "fibonacci.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for fibonacci
;;
(dynamic-wind
  (lambda ()
    (test-begin "fibonacci-test" 12))
  (lambda ()
    (test-error 'bad-argument #t (fibonacci 'a))
    (let loop ((n -1)
               (expected '(0 0 1 1 2 3 5 8 13 21 34)))
      (cond ((pair? expected)
             (test-eqv 'result (fibonacci n) (car expected))
             (loop (+ n 1) (cdr expected))))))
  (lambda ()
    (test-end)))
