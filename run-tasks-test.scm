;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "run-tasks.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Unit tests for enquue-task, run-tasks, task-yield
;;
(let* ((counts (list->vector  '(0 0 0 0 0)))
       (increment (lambda (index)
                    (vector-set! counts
                                 index
                                 (+ (vector-ref counts index) 1))))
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
  (dynamic-wind
      (lambda ()
        (test-begin "run-tasks-test" 6))
      (lambda ()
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
      (lambda ()
        (test-end))))
