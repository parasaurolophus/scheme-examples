;; Copyright (c) 2026 Kirk Rader

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Return a newly created First In, First Out queue containing the given
;; elements
;;
(define (make-fifo . elements)
  (let ((fifo (cons '() '())))
    (for-each (lambda (element)
                (fifo-enqueue fifo element))
              elements)
    fifo))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Remove and return the element at the front of the given queue.
;;
;; Throw an error exception if the queue is empty.
(define (fifo-dequeue fifo)
  (let ((head (car fifo)))
    (if (pair? head)
        (let ((element (car head)))
          (set-car! fifo (cdr head))
          (if (null?  (car fifo))
              (set-cdr! fifo '()))
          element)
        (error "empty fifo"))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Return #t if the given fifo queue contains no elements, #f otherwise.
;;
(define (fifo-empty? fifo)
  (null? (car fifo)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Add the given element to the end of the given fifo queue.
;;
(define (fifo-enqueue fifo element)
  (let ((tail (cdr fifo))
        (entry (cons element '())))
    (if (pair? tail)
        (set-cdr! tail entry)
        (set-car! fifo entry))
    (set-cdr! fifo entry)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Return the number of elements in the given fifo queue.
;;
(define (fifo-length fifo)
  (length (car fifo)))
