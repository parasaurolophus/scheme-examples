;; Copyright (c) 2026 Kirk Rader

(load "data-structures.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage example for make-fifo, fifo-dequeue, & fifo-empty?
;;
;; Expected output:
;;
;;     0
;;     1
;;     2
;;
(newline)
(display "fifo")
(newline)

(let ((fifo (make-fifo 0 1 2)))
  (let loop ((empty? (fifo-empty? fifo)))
    (cond ((not empty?)
           (display (fifo-dequeue fifo))
           (newline)
           (loop (fifo-empty? fifo))))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage example for make-lifo, lifo-dequeue, & lifo-empty?
;;
;; Expected output:
;;
;;     2
;;     1
;;     0
;;
(newline)
(display "lifo")
(newline)

(let ((lifo (make-lifo 0 1 2)))
  (let loop ((empty? (lifo-empty? lifo)))
    (cond ((not empty?)
           (display (lifo-dequeue lifo))
           (newline)
           (loop (lifo-empty? lifo))))))
