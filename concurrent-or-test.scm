;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "concurrent-or.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for concurrent-or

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
      (test-begin "concurrent-or-test" 8))
    (lambda ()
      (test-eqv
       'all-false-test
       #f
       (concurrent-or #f #f))
      (test-eqv
       'no-expressions-test
       #f
       (concurrent-or))
      (test-eqv
       'enqueue-task-test
       'a
       (concurrent-or (begin ((enqueue-task) (lambda _ 'a)) #f)))
      (test-eqv
       'lazy-evaluation-test
       'a
       (concurrent-or #f
                      'a
                      (test-assert 'lazy-evaluation-fail #f)))
      (test-eqv
       'return-first-non-false
       'b
       (concurrent-or (finite-loop 0 4 #f)
                      (finite-loop 1 8 'a)
                      (finite-loop 2 6 'b)))
      (test-eqv 'counts0 4 (vector-ref counts 0))
      (test-eqv 'counts1 7 (vector-ref counts 1))
      (test-eqv 'counts2 6 (vector-ref counts 2)))
    (lambda ()
      (test-end)))
