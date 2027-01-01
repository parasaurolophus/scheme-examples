;; Copyright (c) 2027 Kirk Rader

(load "libraries/data-structures.scm")
(load "libraries/unit-testing.scm")

(import (scheme base) data-structures unit-testing)

(call-with-values

    (lambda ()

      (format-test-suite

       "data-structures unit tests"

       (test-case
        "fifo"
        (lambda (fifo)
          (let loop ((empty (fifo-empty? fifo))
                     (expected '(a b c)))
            (if empty
                (if (null? expected)
                    (values #t "success")
                    (values #f (->string "expected values not matched " expected)))
                (let ((entry (fifo-dequeue fifo))
                      (current (car expected)))
                  (if (eqv? entry current)
                      (loop (fifo-empty? fifo) (cdr expected))
                      (values #f (->string "expected " current ", got " entry)))))))
        make-fifo 'a 'b 'c)

       (test-case
        "lifo"
        (lambda (lifo)
          (let loop ((empty (lifo-empty? lifo))
                     (expected '(c b a)))
            (if empty
                (if (null? expected)
                    (values #t "success")
                    (values #f (->string "expected values not matched " expected)))
                (let ((entry (lifo-dequeue lifo))
                      (current (car expected)))
                  (if (eqv? entry current)
                      (loop (lifo-empty? lifo) (cdr expected))
                      (values #f (->string "expected " current ", got " entry)))))))
        make-lifo 'a 'b 'c)))

  (lambda (successes failures exceptions results table)
    (display table)
    (newline)))
