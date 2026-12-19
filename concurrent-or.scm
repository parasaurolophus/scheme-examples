;; Copyright (c) 2026 Kirk Rader

(load "tasks.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; first-true
;;
;; Run the given thunks as tasks (see run-tasks) until one of them
;; returns a value other than #f or they all complete.
;;
;; Return the value of the first thunk to return a non-false value or
;; else #f.
(define (first-true . thunks)
  (call-with-current-continuation
   (lambda (return)
     (for-each (lambda (thunk)
                 (enqueue-task
                  (lambda ()
                    (let ((value (thunk)))
                      (if value
                          (return value))))))
               thunks)
     (dynamic-wind
         (lambda () #f)
         (lambda () (run-tasks))
         (lambda () (clear-task-queue))))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; concurrent-or
;;
;; Evaluate all of the given expressions wrapped in a call to
;; first-true (q.v.) So long as all the resulting tasks call
;; task-yield (q.v.) appropriately, this is like the built-in or form
;; but will evenutally return so long as at least one expression
;; returns a non-false value within a finite amount of time.
;;
;; Return the value of the first expression that avaluates to a
;; non-false value or else #f.
(define-syntax concurrent-or
  (syntax-rules ()
    ((_) #f)
    ((_ expr ...) (first-true (lambda () expr) ...))))
