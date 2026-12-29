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
   expected1
   foo)

  (test-eqv
   (string->symbol (string-append name "-bar"))
   expected2
   bar)

  (test-eqv
   (string->symbol (string-append name "-baz"))
   expected3
   baz))

(dynamic-wind

    (lambda ()
      (test-begin "dynamic-let-tests" 46))

    (lambda ()

      (assert "initial" 'hoo1 'hoo2 'hoo3)

      (let ((foo 'hoo4)
            (bar 'hoo5)
            (baz 'hoo6))
        (assert "lexical" 'hoo1 'hoo2 'hoo3))

      (test-error "empty" #t (test-read-eval-string "(dynanic-let)"))
      (test-error "empty vars & body" #t (test-read-eval-string "(dynamic-let ())"))
      (test-error "empty vars" #t (test-read-eval-string "(dynamic-let () #f)"))
      (test-error "emtpy body" #t (test-read-eval-string "(dynamic-let ((foo 'hoo4)))"))

      (dynamic-let ((foo 'hoo4))
                   (assert "first-var" 'hoo4 'hoo2 'hoo3))

      (assert "restored-2" 'hoo1 'hoo2 'hoo3)

      (dynamic-let
       ((bar 'hoo5))
       (assert "second-var" 'hoo1 'hoo5 'hoo3))

      (assert "restored-3" 'hoo1 'hoo2 'hoo3)

      (dynamic-let
       ((foo 'hoo4)
        (bar 'hoo5))
       (assert "first-two-vars" 'hoo4 'hoo5 'hoo3))

      (assert "restored-4" 'hoo1 'hoo2 'hoo3)

      (let ((resume
             (call-with-current-continuation
              (lambda (return)
                (dynamic-let
                 ((foo 'hoo4)
                  (bar 'hoo5)
                  (baz 'hoo6))
                 (assert "all-three-vars" 'hoo4 'hoo5 'hoo6)
                 (set! foo 'hoo7)
                 (set! bar 'hoo8)
                 (set! baz 'hoo9)
                 (assert "updated" 'hoo7 'hoo8 'hoo9)
                 (call-with-current-continuation
                  (lambda (c) (return c)))
                 (assert "resumed" 'hoo7 'hoo8 'hoo9))))))

        (assert "restored-5" 'hoo1 'hoo2 'hoo3)

        (cond ((procedure? resume) (resume #f))))

      (assert "restored-6" 'hoo1 'hoo2 'hoo3))

    (lambda ()
      (test-end)))
