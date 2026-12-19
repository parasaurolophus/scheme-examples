;; Copyright (c) 2026 Kirk Rader

;; An srfi/23 compatible version of error is defined by default in
;; chicken. In racket, use:
;;
;; (#%require srfi/23)

(load "fifo.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; (run-tasks . tasks)
;;
;; Run the given tasks concurrently. Each task is a procedure of two
;; arguments:
;;
;; yield   - invoke the next-task continuation after enqueuing a new
;;           task to resume the current one
;;
;; enqueue - add a new task to the queue and continue execution of the
;;           current one
;;
(define (run-tasks . tasks)
  (let* ((next-task #f)
         (queue (make-fifo))
         (dequeue (lambda () (fifo-dequeue queue)))
         (empty? (lambda () (fifo-empty? queue)))
         (enqueue (lambda (task) (fifo-enqueue queue task)))
         (yield (lambda ()
                  (call-with-current-continuation
                   (lambda (resume)
                     (enqueue (lambda _ (resume #f)))
                     (next-task #f))))))
    (for-each enqueue tasks)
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
                  (loop ((dequeue) yield enqueue)))))
          (lambda ()
            (set! next-task saved))))))
