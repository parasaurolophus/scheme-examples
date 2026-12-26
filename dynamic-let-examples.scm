;; Copyright (c) 2026 Kirk Rader

(load "dynamic-let.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage examples for dynamic-let

;; Define some global variables
(define foo 'hoo1)
(define bar 'hoo2)
(define baz 'hoo3)

;; Define a procedure that displays the current values bound to the
;; global variables
(define (p label)
  (display label)
  (display "\t")
  (display foo)
  (display "\t")
  (display bar)
  (display "\t")
  (display baz)
  (newline))

;; Invoke p at top level
;;
;; Outputs:
;;
;;     top 1   hoo1    hoo2    hoo3
(p "top 1")

;; Invoke p with lexically scoped variables whose names happen to
;; match the global ones
;;
;; Outputs:
;;
;;     let     hoo1    hoo2    hoo3
(let ((foo 'hoo4)
      (bar 'hoo5))
  (p "let"))

;; Invoke p with global variables' values controlled by dynamic-let
;;
;; Outputs:
;;
;;     one     hoo4    hoo5    hoo6
;;     two     hoo7    hoo8    hoo9
(define resume
  (call-with-current-continuation
   (lambda (return)
     (dynamic-let
      ((foo 'hoo4)
       (bar 'hoo5)
       (baz 'hoo6))
      (p "one")
      (set! foo 'hoo7)
      (set! bar 'hoo8)
      (set! baz 'hoo9)
      (p "two")
      (call-with-current-continuation
       (lambda (c)
         (return c)))
      (p "three")))))

;; Invoke p again at top level
;;
;; Outputs:
;;
;;     top 2   hoo1    hoo2    hoo3
(p "top 2")

;; Resume the previously exited invocation of dynamic-let
;;
;; Outputs:
;;
;;     three   hoo7    hoo8    hoo9
(cond ((procedure? resume) (resume #f)))

;; Invoke p a third time at top level
;;
;; Outputs:
;;
;;     top 3   hoo1    hoo2    hoo3
(p "top 3")
