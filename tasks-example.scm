;; Copyright (c) 2026 Kirk Rader

(load "tasks.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage example for enqueue-task, run-tasks, & task-yield
;;
;; Expected output:
;;
;;     1
;;     2
;;     3
;;     4
;;     5
;;
(define (task1)
  (display 1)
  (newline)
  (task-yield)
  (display 3)
  (newline))

(define (task2)
  (enqueue-task
   (lambda ()
     (display 4)
     (newline)
     5))
  (display 2)
  (newline))

(display
 (run-tasks task1 task2))

(newline)
