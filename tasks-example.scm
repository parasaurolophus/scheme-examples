;; Copyright (c) 2026 Kirk Rader

(load "tasks.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage example for enqueue-task, run-tasks, & task-yield
;;
;; Expected output:
;;
;;     1 0
;;     2 0
;;     3 0
;;     0 0 1
;;     2 1
;;     3 1
;;     1 1 2
;;     3 2
;;     2 2 3
;;     3 3 4
;;     (3 3)
;;
(define (make-example-task n)
  (lambda ()
    (let loop ((count 0))
      (cond
       ((< count n)
        (display n)
        (display #\space)
        (display count)
        (newline)
        (task-yield)
        (loop (+ count 1)))
       (else
        (enqueue-task
         (lambda ()
           (display n)
           (display #\space)
           (display count)
           (newline)
           (list n count)))
        n)))))

(let loop ((tasks '())
           (n 3))
  (if (>= n 0)
      (loop (cons (make-example-task n) tasks) (- n 1))
      (let ((result (apply run-tasks tasks)))
        (display result)
        (newline))))
