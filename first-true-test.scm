;; Copyright (c) 2026 Kirk Rader

(import srfi-64)

(load "first-true.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for first-true

(define (finite-loop n value)
  (lambda (yield _)
    (let loop ((count 0))
      (cond ((< count n)
             (yield)
             (loop (+ count 1)))
            (else
             value)))))

(define (infinite-loop yield _)
  (let loop ((count 0))
    (yield)
    (loop (+ count 1))))

(dynamic-wind
    (lambda ()
      (test-begin "first-true-test" 3))
    (lambda ()
      (test-eqv
       'empty-false
       #f
       (first-true))
      (test-eqv
       'first-non-false
       'a
       (first-true
        (finite-loop 3 #f)
        infinite-loop
        (finite-loop 6 'a)))
      (test-eqv
       'all-false
       #f
       (first-true
        (lambda _ #f)
        (lambda _ #f))))
    (lambda ()
      (test-end)))
