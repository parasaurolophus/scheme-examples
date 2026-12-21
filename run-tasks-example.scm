;; Copyright (c) 2026 Kirk Rader

(load "run-tasks.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage example for run-tasks
;;
;; Expected output:
;;
;;     1
;;     2
;;     3
;;     4
;;     5
;;
(define (task1 yield _)
  (display 1)
  (newline)
  (yield)
  (display 3)
  (newline))

(define (task2 yield enqueue)
  (enqueue
   (lambda _
     (display 4)
     (newline)
     5))
  (display 2)
  (newline))

(display
 (run-tasks task1 task2))

(newline)
