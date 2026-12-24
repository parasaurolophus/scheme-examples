;; Copyright (c) 2026 Kirk Rader

(load "dynamic-let.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage examples for dynamic-let
;;
(define foo 'baz)
(define bar 'waka)

(define (p)
  (newline)
  (display foo)
  (newline)
  (display bar)
  (newline))

(p)

(let ((foo 'hoo1)
      (bar 'hoo2))
  (p))

(define r
  (call-with-current-continuation
   (lambda (return)
     (dynamic-let ((foo 'hoo1)
                   (bar 'hoo2))
                  (p)
                  (set! foo 'hoo3)
                  (set! bar 'hoo4)
                  (p)
                  (call-with-current-continuation
                   (lambda (resume)
                     (return resume)))
                  (p)))))

(p)

(if (procedure? r)
    (r #f))

(p)
