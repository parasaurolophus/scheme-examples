;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Lightly adapted to R5RS from Dybvig & Hieb, "Engines from
;; Continuations" [1988]
;;
;; This is the simplest version of the engines abstractions presented
;; in D&H88. It requires the smallest amount of code and is easiest to
;; understand of the versions presented in that paper, but has certain
;; limitations (e.g. strictly sequential engine execution).

(define decrement-timer! #f)
(define make-engine #f)
(define engine-block #f)
(define engine-return #f)

(letrec ((active? #f)
         (do-return #f)
         (do-expire #f)
         (clock 0)
         (handler '())
         (timer-handler
          (lambda ()
            (start-timer!
             (call-with-current-continuation do-expire)
             timer-handler)))
         (start-timer!
          (lambda (ticks new-handler)
            (set! handler new-handler)
            (set! clock ticks)))
         (stop-timer!
          (lambda ()
            (let ((remaining clock))
              (set! clock 0)
              (set! handler '())
              remaining)))
         (new-engine
          (lambda (resume)
            (lambda (ticks return expire)
              (if active?
                  (error 'engine "attempt to nest engines")
                  (set! active? #t))
              ((call-with-current-continuation
                (lambda (escape)
                  (set! do-return
                        (lambda (value ticks)
                          (set! active? #f)
                          (escape (lambda () (return value ticks)))))
                  (set! do-expire
                        (lambda (resume)
                          (set! active? #f)
                          (escape (lambda () (expire (new-engine resume))))))
                  (resume ticks))))))))

  (set! decrement-timer!
        (lambda ()
          (cond ((> clock 0)
                 (set! clock (- clock 1))
                 (cond ((< clock 1)
                        (let ((h handler))
                          (stop-timer!)
                          (h))))))))

  (set! make-engine
        (lambda (thunk)
          (new-engine
           (lambda (ticks)
             (start-timer! ticks timer-handler)
             (engine-return (thunk))))))

  (set! engine-block
        (lambda ()
          (call-with-current-continuation
           (lambda (_)
             (do-expire)))))

  (set! engine-return
        (lambda (value)
          (if active?
              (let ((ticks (stop-timer!)))
                (do-return value ticks))
              (error 'engine "no engine running")))))

(define (first-true . thunks)
  (letrec ((head '())
           (tail '())
           (enqueue (lambda (engine)
                      (cond ((pair? tail)
                             (set-cdr! tail (cons engine '()))
                             (set! tail (cdr tail)))
                            (else
                             (set! head (cons engine '()))
                             (set! tail head)))))
           (dequeue (lambda ()
                      (let ((engine (car head)))
                        (set! head (cdr head))
                        (cond ((null? head)
                               (set! tail '())))
                        engine)))
           (run (lambda ()
                  (and (pair? head)
                       ((dequeue)
                        1
                        (lambda (result _ticks) (or result (run)))
                        (lambda (engine) (enqueue engine) (run)))))))
    (for-each (lambda (thunk)
                (enqueue (make-engine thunk)))
              thunks)
    (run)))

(define-syntax concurrent-or
  (syntax-rules ()
    ((_)
     #f)
    ((_ expression ...)
     (first-true (lambda () (decrement-timer!) expression) ...))))
