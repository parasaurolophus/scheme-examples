;; Copyright (c) 2027 Kirk Rader

(define-library dynamic-binding

  (export dynamic-let)

  (import (scheme base))

  (begin
    
    ;; Temporarily set currently bound variables to new values within
    ;; the dynamic extent of dynamic-let.
    ;;
    ;; I.e. this is like let, but sets and restores the values of the
    ;; specified existing variable bindings without introducing a new
    ;; lexical scope on (re-)entry and exit.
    ;;
    ;; Note that this is a R7RS-compatible, old-school Lisp way of
    ;; providing similar functionality to that which is intended by
    ;; `make-parameter` and `parameterize` from R7RS but without
    ;; introducing the extra closure required by the newer
    ;; spec. I.e. in this case the dynamic variables remain simple
    ;; variables not requiring de-referencing by invoking them as
    ;; procedures but without the additional features conferred by
    ;; supporting extra conversion arguments to such procedures. Which
    ;; is "better" is a matter of taste and use-case. But, as noted,
    ;; this version conforms to ancient Lisp tradition and more
    ;; closely aligns with "pure" λ-Calculus syntax and semantics.
    ;;
    (define-syntax dynamic-let
      (syntax-rules ()

        ((_) (syntax-error "dynamic-let: missing variables, empty body"))

        ((_ ()) (syntax-error "dynamic-let: empty variables & body"))

        ((_ () body ...) (syntax-error "dynamic-let: empty variables"))

        ((_ ((name expression) ...)) (syntax-error "dynamic-let: empty body"))

        ;; invoke helper
        ((_ ((name expression) ...) body ...)
         (dynamic-let
          "helper"
          (name ...)
          ()
          ()
          ((name expression) ...)
          body ...))

        ;; add temporary variables for the next name
        ((_ "helper"
            (name1 name2 ...)
            (saved1 ...)
            (value1 ...)
            ((name expression) ...)
            body ...)
         (dynamic-let
          "helper"
          (name2 ...)
          (saved2 saved1 ...)
          (value2 value1 ...)
          ((name expression) ...)
          body ...))

        ;; emit final transformation when all names have been assigned
        ;; temporary variables
        ((_ "helper"
            ()
            (saved ...)
            (value ...)
            ((name expression) ...)
            body ...)
         (let ((saved name) ...)
           (let ((value expression) ...)
             (dynamic-wind
                 (lambda () (set! name value) ...)
                 (lambda () body ...)
                 (lambda ()
                   (begin
                     (set! value name)
                     (set! name saved))
                   ...)))))))))
