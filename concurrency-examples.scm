;; Copyright (c) 2026 Kirk Rader

(load "concurrency.scm")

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
(let ((task1 (lambda (yield _)
               (display 1)
               (newline)
               (yield)
               (display 3)
               (newline)))
      (task2 (lambda (yield enqueue)
               (enqueue
                (lambda _
                  (display 4)
                  (newline)
                  5))
               (display 2)
               (newline))))
  (newline)
  (display "run-tasks")
  (newline)
  (display
   (run-tasks task1 task2))
  (newline))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage example for first-true
;; Usage example for first-true
;;
;; Expected output:
;;
;;     a 0
;;     ∞ 0
;;     b 0
;;     a 1
;;     ∞ 1
;;     b 1
;;     a 2
;;     ∞ 2
;;     b 2
;;     a
;;
(let ((finite-loop (lambda (label n)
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
                                label))))))
      (infinite-loop (lambda (yield _)
                       (let loop ((count 0))
                         (display '∞)
                         (display " ")
                         (display count)
                         (newline)
                         (yield)
                         (loop (+ count 1))))))
  (newline)
  (display "first-true")
  (newline)
  (display
   (first-true
    (finite-loop 'a 3)
    infinite-loop
    (finite-loop 'b 4)))
  (newline))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage exmple for concurrent-or
;;
;; Expected output:
;;
;;     a 0
;;     b 0
;;     c 0
;;     a 1
;;     b 1
;;     c 1
;;     b 2
;;     c 2
;;     b 3
;;     c 3
;;     b 4
;;     c
;;
(let ((finite-loop (lambda (label n value)
                     (let loop ((count 0))
                       (cond ((< count n)
                              (display label)
                              (display " ")
                              (display count)
                              (newline)
                              ((task-yield))
                              (loop (+ count 1)))
                             (else
                              value)))))
      (infinite-loop (lambda (label)
                       (let loop ((count 0))
                         (display label)
                         (display " ")
                         (display count)
                         (newline)
                         ((task-yield))
                         (loop (+ count 1))))))
  (newline)
  (display "concurrent-or")
  (newline)
  (display
   (concurrent-or
    (finite-loop 'a 2 #f)
    (infinite-loop 'b)
    (finite-loop 'c 4 'c)))
  (newline))
