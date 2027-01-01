;; Copyright (c) 2026 Kirk Rader

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; A simple unit testing framework for R7RS Scheme.
;;
;; Unlike SRFI 64, this framework does not write any files, nor does
;; it directly send any output to the default output port. Instead,
;; the test results are returned in a list of records together with
;; summary statistics as multiple values. It also provides procedures
;; to create human-readable output.

(define-library unit-testing

  (export ->string
          expected
          false?
          format-test-results
          format-test-suite
          format-test-summary
          test-case
          test-result?
          test-result-diagnostic
          test-result-label
          test-result-outcome
          test-result-value
          test-results
          test-suite
          true?)

  (import (scheme base)
          (scheme write))

  (begin

    ;; Data structure representing the outcome of having performed a
    ;; test-case (q.v.)
    ;;
    (define-record-type test-result
      (make-test-result label value diagnostic outcome)
      test-result?
      (label test-result-label)
      (value test-result-value)
      (diagnostic test-result-diagnostic)
      (outcome test-result-outcome))

    ;; Dynamic variables used during the execution of a test-suite.
    ;;
    (define exceptions-raised (make-parameter 0))
    (define failed-tests (make-parameter 0))
    (define successful-tests (make-parameter 0))
    (define head (make-parameter '()))
    (define tail (make-parameter '()))

    ;; Convert the given sequence of arguments to a single string
    ;;
    (define (->string .  args)
      (let ((port (open-output-string)))
        (for-each (lambda (arg) (display arg port)) args)
        (get-output-string port)))

    ;; Append the given test case results to the output
    ;;
    (define (append-results results)
      (cond ((pair? (tail))
             (set-cdr! (tail) (cons results '()))
             (tail (cdr (tail))))
            (else
             (head (cons results '()))
             (tail (head)))))

    ;; Return a procedure that can be used as a success? predicate for
    ;; test-case (q.v.)
    ;;
    ;; The returned procedure, itself, returns two values. The first
    ;; value is #t if the given comparator returns non-false when
    ;; passed the value returned by the test-case and the given
    ;; expected value (in that order) or #f otherwise . The second
    ;; value is a diagnostic string describing the first value.
    ;;
    (define (expected comparator expected)
      (lambda (value)
        (let ((outcome (comparator value expected)))
          (if outcome
              (values #t "success")
              (let ((port (open-output-string)))
                (display expected port)
                (display " expected" port)
                (values #f (get-output-string port)))))))

    ;; A procdure that can be used as a success? predicate for
    ;; test-case (q.v.)
    ;;
    ;; This returns two values. The first return value is #t if the
    ;; given values is #f or #f otherwise. The second value is a
    ;; diagnostic string describing the first value.
    ;;
    (define (false? value)
      (if value
          (values #f "expected #f")
          (values #t "success")))

    ;; Format the test-results list as a markdown table
    ;;
    (define (format-test-results test-results)
      (let ((cells (map
                     (lambda (test-result)
                       (list (->string " " (test-result-label test-result) " ")
                             (->string " " (test-result-value test-result) " ")
                             (->string " " (test-result-diagnostic test-result) " ")
                             (if (test-result-outcome test-result) " passed " " failed ")))
                     test-results)))
        (set! cells
              (cons
               (list " test "
                     " value "
                     " diagonstic "
                     " outcome ")
               (cons
                (list "-"
                      "-"
                      "-"
                      "-")
                cells)))
        (markdown-table cells (max-widths cells))))

    ;; Invoke the body forms wrapped in a test-suite (q.v.) and
    ;; display the formatted results
    ;;
    (define-syntax format-test-suite
      (syntax-rules ()
        ((_ title body ...)
         (call-with-values
             (lambda ()
               (test-suite (lambda () body ...)))
           (lambda (successes failures exceptions results)
             (let ((label title)
                   (port (open-output-string)))
               (display label port)
               (newline port)
               (display (make-string (string-length label) #\=) port)
               (newline port)
               (newline port)
               (display "summary" port)
               (newline port)
               (display "-------" port)
               (newline port)
               (newline port)
               (display (format-test-summary successes failures exceptions) port)
               (newline port)
               (newline port)
               (display "test results" port)
               (newline port)
               (display "------------" port)
               (newline port)
               (newline port)
               (display (format-test-results results) port)
               (newline port)
               (values successes failures exceptions results (get-output-string port))))))))

    ;; Format the test summary statistics
    ;;
    (define (format-test-summary successes failures exceptions)
      (let ((cells (list (list " successful tests "
                               " failed tests "
                               " exceptions raised ")
                         (list "-" "-" "-")
                         (list (->string " " successes " ")
                               (->string " " failures " ")
                               (->string " " exceptions " ")))))
        (markdown-table cells (max-widths cells))))

    ;; Convert the given list of lists of strings to a single string
    ;; containing a markdown table aligned using the given vector of
    ;; column widths
    ;;
    (define (markdown-table cells widths)
      (let ((port (open-output-string)))
        (let next-row ((rows cells)
                       (count 0))
          (when (pair? rows)
            (let next-column ((index 0)
                              (columns (car rows)))
              (when (pair? columns)
                (display "|" port)
                (display
                 (pad
                  (car columns)
                  (vector-ref widths index)
                  (if (= count 1) #\- #\space))
                 port)
                (next-column (+ index 1) (cdr columns))))
            (display "|" port)
            (newline port)
            (next-row (cdr rows) (+ count 1))))
        (get-output-string port)))

    ;; Return a vector of the columns widths to use for the given list
    ;; of lists of strings
    ;;
    (define (max-widths cells)
      (let ((widths (make-vector (length (car cells)) 0)))
        (for-each
         (lambda (row)
           (let loop ((columns row)
                      (index 0))
             (when (pair? columns)
               (vector-set! widths index (max (vector-ref widths index)
                                              (string-length (car columns))))
               (loop (cdr columns) (+ index 1)))))
         cells)
        widths))

    ;; Return the given string with enough of the specified character
    ;; appended such that it is at least the specified length
    ;;
    (define (pad str min-len ch)
      (let ((len (string-length str)))
        (if (< len min-len)
            (string-append str (make-string (- min-len len) ch))
            str)))

    ;; Apply the given procedure to the given arguments in the context
    ;; of an individual test case
    ;;
    ;; label    - Displayed before evaluating the test case
    ;;
    ;; success? - Predicate applied to the result of evaluating the
    ;;            test case
    ;;
    ;; procedure - The procedure under test
    ;;
    ;; arguments - The procedure arguments for this test case
    ;;
    ;; The test case will be evaluated with an exception handler such
    ;; that an exception that is thrown when evaluating the test case
    ;; will be passed to the success? predicate as if it were the
    ;; result of applying the given procedure to the given
    ;; arguments. This allows testing for expected exceptions but must
    ;; be accounted for when implementing success? predicates.
    ;;
    ;; As a side-effect, (succesful-tests) will be incremented if
    ;; success? returns non-#f, (failed-tests) will be incremented if
    ;; success? returns #f, and (exceptions-raised) will be
    ;; incremented if an exception is thrown without regard to the
    ;; value returned by success?
    ;;
    (define (test-case label success? procedure . arguments)
      (let ((result (call/cc
                     (lambda (resume)
                       (with-exception-handler
                        (lambda (exception)
                          (exceptions-raised (+ (exceptions-raised) 1))
                          (resume exception))
                        (lambda () (apply procedure arguments)))))))
        (call-with-values
            (lambda () (success? result))
          (lambda (outcome diagnostic)
            (if outcome
                (successful-tests (+ (successful-tests) 1))
                (failed-tests (+ (failed-tests) 1)))
            (append-results (make-test-result label result diagnostic outcome))))))

    ;; Return (successful-tests) (failed-tests) (exceptions-raised) as
    ;; multiple values
    ;;
    (define (test-results)
      (values (successful-tests)
              (failed-tests)
              (exceptions-raised)
              (head)))

    ;; Invoke the given thunk with (exceptions-raised), (failed-tests)
    ;; and (successful-tests) parameterized to 0
    ;;
    (define (test-suite thunk)
      (parameterize ((exceptions-raised 0)
                     (failed-tests 0)
                     (successful-tests 0)
                     (head '())
                     (tail '()))
        (thunk)
        (test-results)))

    ;; A procdure that can be used as a success? predicate for
    ;; test-case (q.v.)
    ;;
    ;; This returns two values. The first return value is #f if the
    ;; given value is #f or #t otherwise. The second value is a
    ;; diagnostic string describing the first return value.
    ;;
    (define (true? value)
      (if value
          (values #t "success")
          (values #f "expected a value other than #f")))))
