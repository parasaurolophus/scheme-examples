;; Copyright (c) 2026 Kirk Rader

(load "first-true.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage example for first-true

(define (finite-loop label n)
  (lambda (yield _)
    (let loop ((count 0))
      (cond ((< count n)
             (display label)
             (display " ")
             (display count)
             (newline)
             (yield)
             (loop (+ count 1)))
            (else
             label)))))

(define (infinite-loop yield _)
  (let loop ((count 0))
    (display '∞)
    (display " ")
    (display count)
    (newline)
    (yield)
    (loop (+ count 1))))

(display
 (first-true
  (finite-loop 'a 3)
  infinite-loop
  (finite-loop 'b 4)))

(newline)
