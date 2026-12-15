;; Copyright (c) 2026 Kirk Rader

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Invoke any procedure in Continuationn Passing Style
;;
;; For example:
;;
;;     (cps + 1 2 3 (lambda (x) x))
;;
;; expands to:
;;
;;     ((lambda (x) x) (+ 1 2 3))
;;
;; and:
;;
;;     (cps + 1 2 (lambda (s) (cps + s 3 (lambda (x) x))))
;;
;; expands to:
;;
;;     ((lambda (s)
;;         ((lambda (x) x)
;;             (+ s 3)))
;;         (+ 1 2))
;;
;; Note that tail-call optimization means that, in Scheme, CPS is not
;; intrinsically subject to stack overflow issues but care must be
;; in designing programs in this style (though there are rarely
;; compelling reasons to do so at the application level).
(define-syntax cps
  (syntax-rules ()
    ((_ procedure continue)
     (continue (procedure)))
    ((_ procedure expression ... continue)
     (continue (procedure expression ...)))))
