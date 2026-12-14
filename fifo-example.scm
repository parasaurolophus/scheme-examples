;; Copyright (c) 2026 Kirk Rader

(load "fifo.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage example for make-fifo, fifo-dequeue, & fifo-empty?
;;
(define fifo (make-fifo 0 1 2))

(let loop ((empty? (fifo-empty? fifo))
           (count 0))
  (cond ((not empty?)
         (display (fifo-dequeue fifo))
         (newline)
         (loop (fifo-empty? fifo) (+ count 1)))))
