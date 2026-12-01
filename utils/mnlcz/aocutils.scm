(define-module (mnlcz aocutils)
  #:use-module (ice-9 textual-ports)
  #:export (get-real-input))

(define (get-real-input year day)
  (let ((cwd (basename (getcwd))))
    (cond
      ((string=? cwd "adventofcode")
       (call-with-input-file (string-append (getcwd)
                                            "/"
                                            year
                                            "/inputs/"
                                            day
                                            ".txt")
         get-string-all))
      ((string=? cwd "guile")
       (call-with-input-file (string-append (getcwd) "/../inputs/1.txt")
         get-string-all))
      (else (exit 1)))))
