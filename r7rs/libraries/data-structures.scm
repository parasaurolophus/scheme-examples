;; Copyright (c) 2027 Kirk Rader

(define-library

    data-structures

  (export fifo?
          fifo-dequeue
          fifo-empty?
          fifo-enqueue
          lifo?
          lifo-dequeue
          lifo-empty?
          lifo-enqueue
          make-fifo
          make-lifo)

  (import (scheme base))

  (begin

    (define-record-type fifo
      (make-fifo_ head tail)
      fifo?
      (head fifo-head set-fifo-head!)
      (tail fifo-tail set-fifo-tail!))

    (define-record-type lifo
      (make-lifo_ entries)
      lifo?
      (entries lifo-entries set-lifo-entries!))

    (define (fifo-dequeue fifo)
      (let ((head (fifo-head fifo)))
        (if (pair? head)
            (let ((entry (car head)))
              (set-fifo-head! fifo (cdr head))
              (when (null? (fifo-head fifo))
                (set-fifo-tail! fifo '()))
              entry)
            (error "empty FIFO" fifo))))

    (define (fifo-empty? fifo)
      (null? (fifo-head fifo)))

    (define (fifo-enqueue fifo entry)
      (let* ((slot (cons entry '()))
             (tail (fifo-tail fifo)))
        (cond ((pair? tail)
               (set-cdr! tail slot)
               (set-fifo-tail! fifo slot))
              (else
               (set-fifo-head! fifo slot)
               (set-fifo-tail! fifo slot)))))

    (define (lifo-dequeue lifo)
      (let ((entries (lifo-entries lifo)))
        (if (pair? entries)
            (let ((entry (car entries)))
              (set-lifo-entries! lifo (cdr entries))
              entry)
            (error "empty LIFO" lifo))))

    (define (lifo-empty? lifo)
      (null? (lifo-entries lifo)))

    (define (lifo-enqueue lifo entry)
      (set-lifo-entries! lifo (cons entry (lifo-entries lifo))))

    (define (make-fifo . entries)
      (let ((f (make-fifo_ '() '())))
        (for-each (lambda (entry) (fifo-enqueue f entry)) entries)
        f))

    (define (make-lifo . entries)
      (let ((l (make-lifo_ '())))
        (for-each (lambda (entry) (lifo-enqueue l entry)) entries)
        l))))
