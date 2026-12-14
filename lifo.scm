;; Copyright (c) 2026 Kirk Rader

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Return a newly created Last In, First Out queue containing the given
;; elements
;;
(define (make-lifo . elements)
  (let ((lifo '(())))
    (for-each (lambda (element)
                (lifo-enqueue lifo element))
              elements)
    lifo))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Remove and return the element at the front of the given lifo queue.
;;
;; Throw an error exception if the queue is empty.
(define (lifo-dequeue lifo)
  (let ((head (car lifo)))
    (if (pair? head)
        (let ((element (car head)))
          (set-car! lifo (cdr head))
          element)
        (error "empty lifo"))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Return #t if the given lifo queue contains no elements, #f otherwise.
;;
(define (lifo-empty? lifo)
  (null? (car lifo)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Add the given element to the front of the given lifo queue.
;;
(define (lifo-enqueue lifo element)
  (set-car! lifo (cons element (car lifo))))
