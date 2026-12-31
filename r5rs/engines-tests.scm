;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for engines

(import srfi-64)
(load "engines.scm")

(define counts #(0 0 0))

(define (finite-loop index n result)
  (let loop ((count 0))
    (decrement-timer!)
    (cond ((>= count n) result)
          (else
           (vector-set! counts index (+ (vector-ref counts index) 1))
           (loop (+ count 1))))))

(define (infinite-loop index)
  (let loop ((count 0))
    (decrement-timer!)
    (vector-set! counts index (+ (vector-ref counts index) 1))
    (loop (+ count 1))))

(dynamic-wind

    (lambda ()
      (test-begin "engines-tests" 4))

    (lambda ()
      (test-eqv
       'result
       (concurrent-or (finite-loop 0 4 #f)
                      (infinite-loop 1)
                      (finite-loop 2 6 2))
       2)
      (test-eqv 'counts0 (vector-ref counts 0) 4)
      (test-eqv 'counts1 (vector-ref counts 1) 7)
      (test-eqv 'counts2 (vector-ref counts 2) 6))

    (lambda ()
      (test-end)))
