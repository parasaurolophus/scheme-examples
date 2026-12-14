;; Copyright (c) 2026 Kirk Rader

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Invoke any procedure in Continuationn Passing Style
;;
(define-syntax cps
  (syntax-rules ()
    ((_ procedure continue)
     (continue (procedure)))
    ((_ procedure expression ... continue)
     (continue (procedure expression ...)))))
