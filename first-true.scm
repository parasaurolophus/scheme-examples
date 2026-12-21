;; Copyright (c) 2026 Kirk Rader

;; use r7rs make-parameter and parameterize
(import (scheme base))

(load "run-tasks.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; first-true
;;
;; Run the given thunks as tasks (see run-tasks) until one of them
;; returns a value other than #f or they all complete.
;;
;; Return the value of the first thunk to return a non-false value or
;; else #f.
;;
(define (first-true . tasks)
  (call-with-current-continuation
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
