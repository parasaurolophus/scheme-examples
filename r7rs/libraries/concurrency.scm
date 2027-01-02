;; Copyright (c) 2027 Kirk Rader

(define-library concurrency

  (export concurrent-or
          enqueue-task
          first-true
          run-tasks
          task-yield)

  (import (scheme base))

  (begin

    ;; Run the given tasks concurrently. Each task is a procedure of
    ;; two arguments:
    ;;
    ;; yield - invoke the next-task continuation after enqueuing a new
    ;;         task to resume the current one
    ;;
    ;; enqueue - add a new task to the queue and continue execution of
    ;;           the current one
    ;;
    (define (run-tasks . tasks)
      (let* ((next-task #f)
             (head '())
             (tail '())
             (dequeue (lambda ()
                        (if (pair? head)
                            (let ((task (car head)))
                              (set! head (cdr head))
                              (when (null? head)
                                (set! tail '()))
                              task)
                            (error "task queue undeflow"))))
             (enqueue (lambda (task)
                        (cond ((pair? tail)
                               (set-cdr! tail (cons task '()))
                               (set! tail (cdr tail)))
                              (else
                               (set! head (cons task '()))
                               (set! tail head)))))
             (yield (lambda ()
                      (call/cc
                       (lambda (resume)
                         (enqueue (lambda _ (resume #f)))
                         (next-task #f))))))
        (for-each enqueue tasks)
        (let ((saved next-task))
          (dynamic-wind
              (lambda () #f)
              (lambda ()
                (let loop ((result #f))
                  (call/cc
                   (lambda (continue)
                     (set! next-task continue)))
                  (if (null? head)
                      result
                      (loop ((dequeue) yield enqueue)))))
              (lambda ()
                (set! next-task saved))))))

    ;; Run the given tasks (see run-tasks) until one of them returns a
    ;; value other than #f or they all complete.
    ;;
    ;; Return the value of the first thunk to return a non-false value or
    ;; else #f.
    ;;
    (define (first-true . tasks)
      (call/cc
       (lambda (return)
         (apply
          run-tasks
          (map
           (lambda (task)
             (lambda (yield enqueue)
               (let ((result (task yield enqueue)))
                 (if result
                     (return result)
                     #f))))
           tasks)))))

    ;; Dynamic variable holding current yield procedure, if any.
    ;;
    ;; See run-tasks
    ;;
    (define task-yield (make-parameter (lambda () (error "concurrent-or not running"))))

    ;; Dynamic variable holding current enqueue procedure, if any.
    ;;
    ;; See run-tasks
    ;;
    (define enqueue-task (make-parameter (lambda (task) (error "concurrent-or not running" task))))

    ;; Evaluate all of the given expressions wrapped in a call to
    ;; first-true (q.v.) with task-yield and enqueue-task bound. So long
    ;; as all the resulting tasks call task-yield appropriately, this is
    ;; like the built-in or form but will evenutally return so long as at
    ;; least one expression returns a non-false value within a finite
    ;; amount of time.
    ;;
    ;; Return the value of the first expression that avaluates to a
    ;; non-false value or else #f.
    (define-syntax concurrent-or
      (syntax-rules ()
        ((_) #f)
        ((_ expr ...) (first-true
                       (lambda (yield enqueue)
                         (parameterize ((task-yield yield)
                                        (enqueue-task enqueue))
                           expr))
                       ...))))))
