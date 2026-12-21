;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "concurrency.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for run-tasks, first-true, & concurrent-or
;;
(dynamic-wind

    (lambda ()
      (test-begin "concurrency-tests" 17))

    (lambda ()

      ;; Unit tests for run-tasks
      (let* ((counts (list->vector  '(0 0 0 0 0)))
             (increment (lambda (index)
                          (vector-set! counts
                                       index
                                       (+
                                        (vector-ref counts index)
                                        1))))
             (make-test-task (lambda (n)
                               (lambda (yield enqueue)
                                 (let loop ((count 0))
                                   (cond
                                    ((< count n)
                                     (increment n)
                                     (yield)
                                     (loop (+ count 1)))
                                    (else
                                     (enqueue
                                      (lambda _
                                        (increment 4)
                                        (list n count)))
                                     n)))))))
        (let loop ((tasks '())
                   (n 3))
          (if (>= n 0)
              (loop (cons (make-test-task n) tasks) (- n 1))
              (test-equal 'result '(3 3) (apply run-tasks tasks))))
        (test-eqv 'enqueued-tasks-count 4 (vector-ref counts 4))
        (let loop ((n 3))
          (if (>= n 0)
              (let ((count (vector-ref counts n)))
                (test-eqv
                 (string->symbol
                  (string-append "counts" (number->string count)))
                 n
                 count)
                (loop (- n 1))))))

      ;; Unit tests for first-true
      (let ((finite-loop-task (lambda (n value)
                                (lambda (yield _)
                                  (let loop ((count 0))
                                    (cond ((< count n)
                                           (yield)
                                           (loop (+ count 1)))
                                          (else
                                           value))))))
            (infinite-loop-task (lambda (yield _)
                                  (let loop ((count 0))
                                    (yield)
                                    (loop (+ count 1))))))
        (test-eqv
         'empty-false
         #f
         (first-true))
        (test-eqv
         'first-non-false
         'a
         (first-true
          (finite-loop-task 3 #f)
          infinite-loop-task
          (finite-loop-task 6 'a)))
        (test-eqv
         'all-false
         #f
         (first-true
          (lambda _ #f)
          (lambda _ #f))))

      ;; Unit tests for concurrent-or
      (let* ((counts #(0 0 0))
             (finite-loop (lambda (index n value)
                            (let loop ((count 0))
                              (cond ((< count n)
                                     (vector-set! counts index (+ (vector-ref counts index) 1))
                                     ((task-yield))
                                     (loop (+ count 1)))
                                    (else value))))))
        (test-eqv
         'all-false-test
         #f
         (concurrent-or #f #f))
        (test-eqv
         'no-expressions-test
         #f
         (concurrent-or))
        (test-eqv
         'enqueue-task-test
         'a
         (concurrent-or (begin ((enqueue-task) (lambda _ 'a)) #f)))
        (test-eqv
         'lazy-evaluation-test
         'a
         (concurrent-or #f
                        'a
                        (test-assert 'lazy-evaluation-fail #f)))
        (test-eqv
         'return-first-non-false
         'b
         (concurrent-or (finite-loop 0 4 #f)
                        (finite-loop 1 8 'a)
                        (finite-loop 2 6 'b)))
        (test-eqv 'counts0 4 (vector-ref counts 0))
        (test-eqv 'counts1 7 (vector-ref counts 1))
        (test-eqv 'counts2 6 (vector-ref counts 2))))

    (lambda ()
      (test-end)))
