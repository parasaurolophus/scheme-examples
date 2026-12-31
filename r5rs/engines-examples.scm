(load "engines.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage example for engines

(define (finite-loop label n result)
  (let loop ((count 0))
    (decrement-timer!)
    (cond ((>= count n) result)
          (else
           (display label)
           (display " ")
           (display count)
           (newline)
           (loop (+ count 1))))))

(define (infinite-loop label)
  (let loop ((count 0))
    (decrement-timer!)
    (display label)
    (display " ")
    (display count)
    (newline)
    (loop (+ count 1))))

(display
 (concurrent-or (finite-loop 'a 4 #f)
                (infinite-loop '∞)
                (finite-loop 'b 6 'b)))
(newline)
