;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "data-structures.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for fifo & lifo data structures
;;
(dynamic-wind

    (lambda ()
      (test-begin "data-structures-tests" 10))

    (lambda ()

      ;; Unit tests for fifo
      (let ((fifo (make-fifo 0 1 2)))
        (test-eqv 'initial-length 3 (fifo-length fifo))
        (let loop ((empty? (fifo-empty? fifo))
                   (count 0))
          (cond ((not empty?)
                 (test-eqv 'dequeue (fifo-dequeue fifo) count)
                 (loop (fifo-empty? fifo) (+ count 1)))))
        (test-eqv 'final-length 0 (fifo-length fifo))
        (test-error 'empty-raises-exception #t (fifo-dequeue fifo)))

      ;; Unit tests for lifo
      (let ((lifo (make-lifo 0 1 2)))
        (let loop ((empty? (lifo-empty? lifo))
                   (count 0))
          (cond ((not empty?)
                 (test-eqv 'dequeue (lifo-dequeue lifo) (- 2 count))
                 (loop (lifo-empty? lifo) (+ count 1)))))
        (test-error 'empty-raises-exception #t (lifo-dequeue lifo))))

    (lambda ()
      (test-end)))
