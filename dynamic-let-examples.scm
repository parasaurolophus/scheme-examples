;; Copyright (c) 2026 Kirk Rader

(load "dynamic-let.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage examples for dynamic-let

;; Define some global variables
(define foo 'baz)
(define bar 'waka)

;; Define a procedure that displays the current values bound to the
;; global variables
(define (p label)
  (display label)
  (display "\t")
  (display foo)
  (display "\t")
  (display bar)
  (newline))

;; Invoke p at top level
;;
;; Outputs:
;;
;;     top baz waka
(p "top")

;; Invoke p with lexically scoped variables whose names happen to
;; match the global ones
;;
;; Outputs:
;;
;;     let baz waka
(let ((foo 'hoo1)
      (bar 'hoo2))
  (p "let"))

;; Invoke p with global variables' values controlled by dynamic-let
;;
;; Outputs:
;;
;;     one hoo1 hoo2
;;     two hoo3 hoo4
(define resume
  (call-with-current-continuation
   (lambda (return)
     (dynamic-let ((foo 'hoo1)
                   (bar 'hoo2))
                  (p "one")
                  (set! foo 'hoo3)
                  (set! bar 'hoo4)
                  (p "two")
                  (call-with-current-continuation
                   (lambda (c)
                     (return c)))
                  (p "three")))))

;; Invoke p again at top level
;;
;; Outputs:
;;
;;     top baz waka
(p "top")

;; Invoke the continuation returned by the invocation
;;
;; Outputs:
;;
;;     three hoo3 hoo4
(if (procedure? resume)
    (resume #f))

;; Invoke p third time at top level
;;
;; Outputs:
;;
;;     tpp baz waka
(p "top")
