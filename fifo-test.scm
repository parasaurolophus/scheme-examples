;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "fifo.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for make-fifo, fifo-dequeue, fifo-enqueue & fifo-empty?
;;
(dynamic-wind
  (lambda ()
    (test-begin "fifo" 4))
  (lambda ()
    (let ((fifo (make-fifo 0 1 2)))
      (let loop ((empty? (fifo-empty? fifo))
                 (count 0))
        (cond ((not empty?)
               (test-eqv (fifo-dequeue fifo) count)
               (loop (fifo-empty? fifo) (+ count 1)))))
      (test-error (fifo-dequeue fifo))))
  (lambda ()
    (test-end)))
