;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "fifo.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for make-fifo, fifo-dequeue, fifo-enqueue & fifo-empty?
;;
(dynamic-wind
    (lambda ()
      (test-begin "fifo-test" 6))
    (lambda ()
      (let ((fifo (make-fifo 0 1 2)))
        (test-eqv 'initial-length 3 (fifo-length fifo))
        (let loop ((empty? (fifo-empty? fifo))
                   (count 0))
          (cond ((not empty?)
                 (test-eqv 'dequeue (fifo-dequeue fifo) count)
                 (loop (fifo-empty? fifo) (+ count 1)))))
        (test-eqv 'final-length 0 (fifo-length fifo))
        (test-error 'empty-raises-exception #t (fifo-dequeue fifo))))
    (lambda ()
      (test-end)))
