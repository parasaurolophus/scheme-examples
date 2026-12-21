;; Copyright (c) 2026 Kirk Rader

;; use r7rs make-parameter and parameterize
(import (scheme base))

(load "first-true.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Dynamic variable holding current yield procedure, if any.
;;
;; See run-tasks
;;
(define task-yield (make-parameter (lambda () (error "concurrent-or not running"))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Dynamic variable holding current enqueue procedure, if any.
;;
;; See run-tasks
;;
(define enqueue-task (make-parameter (lambda (task) (error "concurrent-or not running" task))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; concurrent-or
;;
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
                   ...))))
