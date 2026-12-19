;; Copyright (c) 2026 Kirk Rader

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; An srfi/23 compatible version of error is defined by default in
;; chicken. In racket, use:
;;
;; (#%require srfi/23)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; (clear-task-queue)

(define clear-task-queue #f)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; (enqueue-task thunk)
;;
;; Schedule the given thunk to be executed by run-tasks.
;;
(define enqueue-task #f)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; (run-tasks . tasks)
;;
;; tasks - A set of thunks to execute.
;;
;; Returns the value returned by the last task to complete or #f if
;; tasks is empty.
;;
;; The task thunks are invoked in a context where task-yield will
;; invoke a continuation to the start of the next iteration of the
;; inner task-scheduling loop.
;;
(define run-tasks #f)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; (task-yield)
;;
;; When invoked by a running task, transfers control back to the
;; run-tasks scheduling loop, which will dequeue and execute the next
;; task. As a side-effect, task-yield enqueues a new task that will
;; resume the one that called it. I.e. (as the name implies) a task
;; calls this procedure to yield execution to the next task while
;; ensuring that it will evntually resume.
;;
;; From the calling task's point of view task-yield appears to be a
;; no-op that takes an amount of time to return that varies
;; unpredictably.
;;
;; Note that calling this from outside a task that is executing under
;; the control of the run-tasks scheduling loop raises an
;; SRFI/23-style error.
;;
(define task-yield #f)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Implementation of enqueue-task, run-tasks, and task-yield in shared
;; lexical environment.
;;
(let* ((next-task (lambda args
                    (apply error (cons "next-task not set" args))))
       (head '())
       (tail '())
       (dequeue (lambda ()
                  (if (pair? head)
                      (let ((task (car head)))
                        (set! head (cdr head))
                        (if (null? head)
                            (set! tail '()))
                        task))))
       (empty? (lambda ()
                 (null? head))))
  (set! clear-task-queue
    (lambda ()
      (set! head '())
      (set! tail '())))
  (set! enqueue-task
    (lambda (task)
      (let ((entry (cons task '())))
        (cond
         ((pair? tail)
          (set-cdr! tail entry)
          (set! tail (cdr tail)))
         (else
          (set! head entry)
          (set! tail head))))))
  (set! run-tasks
    (lambda tasks
      (for-each enqueue-task tasks)
      (let ((saved next-task))
        (dynamic-wind
          (lambda () #f)
          (lambda ()
            (let loop ((result #f))
              (call-with-current-continuation
               (lambda (continue)
                 (set! next-task continue)))
              (if (empty?)
                  result
                  (loop ((dequeue))))))
          (lambda ()
            (set! next-task saved))))))
  (set! task-yield
    (lambda ()
      (call-with-current-continuation
       (lambda (resume)
         (enqueue-task (lambda () (resume #f)))
         (next-task #f))))))
