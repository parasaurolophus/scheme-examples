;; Copyright (c) 2026 Kirk Rader

(load "concurrent-or.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage exmple for concurrent-or
;;
(define (finite-loop label n value)
  (let loop ((count 0))
    (cond ((< count n)
           (display label)
           (display " ")
           (display count)
           (newline)
           ((task-yield))
           (loop (+ count 1)))
          (else
           value))))

(define (infinite-loop label)
  (let loop ((count 0))
    (display label)
    (display " ")
    (display count)
    (newline)
    ((task-yield))
    (loop (+ count 1))))

(display
 (concurrent-or
  (finite-loop 'a 2 #f)
  (infinite-loop 'b)
  (finite-loop 'c 4 'c)))

(newline)
