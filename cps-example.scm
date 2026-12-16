;; Copyright (c) 2026 Kirk Rader

(import srfi-64)
(load "cps.scm")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Usage example for cps
;;
(display (cps + 1 2
              (lambda (x)
                (cps + x 3
                     (lambda (sum) sum)))))
(newline)
