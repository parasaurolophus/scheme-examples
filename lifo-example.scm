;; Copyright (c) 2026 Kirk Rader

(load "lifo.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage example for make-lifo, lifo-dequeue, & lifo-empty?
;;
(define lifo (make-lifo 0 1 2))

(let loop ((empty? (lifo-empty? lifo))
           (count 0))
  (cond ((not empty?)
         (display (lifo-dequeue lifo))
         (newline)
         (loop (lifo-empty? lifo) (+ count 1)))))
