;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "concurrent-or.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for concurrent-or (and, therefore, first-true)

(define counts #(0 0 0))

(define (finite-loop index n value)
  (let loop ((count 0))
    (cond ((< count n)
           (vector-set! counts index (+ (vector-ref counts index) 1))
           ((task-yield))
           (loop (+ count 1)))
          (else value))))

(dynamic-wind
    (lambda ()
      (test-begin "concurrent-or-test" 6))
    (lambda ()
      (test-eqv
       'enqueue-task-test
       (concurrent-or (begin ((enqueue-task (lambda _ 'a))) #f))
       'a)
      (concurrent-or #f
                     (begin (test-assert 'lazy-evaluation-success #t) #t)
                     (test-assert 'lazy-evaluation-fail #f))
      (test-eqv
       'return-first-non-false
       (concurrent-or (finite-loop 0 4 #f)
                      (finite-loop 1 8 'a)
                      (finite-loop 2 6 'b))
       'b)
      (test-eqv 'counts0 (vector-ref counts 0) 4)
      (test-eqv 'counts1 (vector-ref counts 1) 7)
      (test-eqv 'counts2 (vector-ref counts 2) 6))
    (lambda ()
      (test-end)))
