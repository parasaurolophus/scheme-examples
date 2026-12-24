;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "dynamic-let.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for dynamic-let

(define foo 'hoo1)
(define bar 'hoo2)
(define baz 'hoo3)

(define (assert name expected1 expected2 expected3)

  (test-eqv
   (string->symbol (string-append name "-foo"))
   foo
   expected1)

  (test-eqv
   (string->symbol (string-append name "-bar"))
   bar
   expected2)

  (test-eqv
   (string->symbol (string-append name "-baz"))
   baz
   expected3))

(dynamic-wind

    (lambda ()
      (test-begin "dynamic-let-tests" 50))

    (lambda ()
      (let ((count 0))

        (assert "initial" 'hoo1 'hoo2 'hoo3)

        (let ((foo 'hoo4)
              (bar 'hoo5)
              (baz 'hoo6))
          (assert "lexical" 'hoo1 'hoo2 'hoo3))

        (test-eqv "empty" (dynamic-let) #f)
        (assert "initial" 'hoo1 'hoo2 'hoo3)

        (test-eqv "empty vars, empty body" (dynamic-let ()) #f)
        (assert "initial" 'hoo1 'hoo2 'hoo3)

        (test-eqv "empty vars" (dynamic-let () (assert "empty-vars" 'hoo1 'hoo2 'hoo3) 42) 42)
        (assert "initial" 'hoo1 'hoo2 'hoo3)

        (test-eqv "emtpy body" (dynamic-let ((foo (begin (set! count (+ count 1)) 'hoo4)))) #f)
        (test-eqv "expression invoked" count 1)
        (assert "initial" 'hoo1 'hoo2 'hoo3)

        (dynamic-let ((foo 'hoo4))
                     (assert "first-var" 'hoo4 'hoo2 'hoo3))
        (assert "restored-2" 'hoo1 'hoo2 'hoo3)

        (dynamic-let ((bar 'hoo5))
                     (assert "second-var" 'hoo1 'hoo5 'hoo3))
        (assert "restored-3" 'hoo1 'hoo2 'hoo3)

        (dynamic-let ((foo 'hoo4)
                      (bar 'hoo5))
                     (assert "first-two-vars" 'hoo4 'hoo5 'hoo3))
        (assert "restored-4" 'hoo1 'hoo2 'hoo3)

        (dynamic-let ((foo 'hoo4)
                      (bar 'hoo5)
                      (baz 'hoo6))
                     (assert "all-three-vars" 'hoo4 'hoo5 'hoo6))
        (assert "restored-5" 'hoo1 'hoo2 'hoo3)))

    (lambda ()
      (test-end)))
