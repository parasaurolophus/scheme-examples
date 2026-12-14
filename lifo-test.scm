;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "lifo.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for make-lifo, lifo-dequeue, lifo-enqueue & lifo-empty?
;;
(dynamic-wind
  (lambda ()
    (test-begin "lifo" 4))
  (lambda ()
    (let ((lifo (make-lifo 0 1 2)))
      (let loop ((empty? (lifo-empty? lifo))
                 (count 0))
        (cond ((not empty?)
               (test-eqv (lifo-dequeue lifo) (- 2 count))
               (loop (lifo-empty? lifo) (+ count 1)))))
      (test-error (lifo-dequeue lifo))))
  (lambda ()
    (test-end)))
