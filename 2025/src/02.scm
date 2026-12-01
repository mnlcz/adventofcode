(use-modules (ice-9 format)
             (ice-9 rdelim)
             (srfi srfi-1))

(define sample
  "11-22,95-115,998-1012,1188511880-1188511890,222220-222224,1698522-1698528,446443-446449,38593856-38593862,565653-565659,824824821-824824827,2121212118-2121212124")

(define input
  (string-trim-right (call-with-input-file "./2025/inputs/02.txt"
                       read-string)))

(define (ranges in)
  (string-split in #\,))

(define* (is-invalid? n
                      #:optional (log #f))
  "Checks if N is made only of some sequence of digits repeated twice."
  (if (odd? (string-length (number->string n))) #f

      (let* ((num-lst (string->list (number->string n)))
             (chunk-size (quotient (length num-lst) 2)))
        (when log
          (format #t "[LOG] n: ~s; num-lst: ~s; chunk-size: ~s~%" n num-lst
                  chunk-size))
        (if (= 1 chunk-size)
            (char=? (car num-lst)
                    (cadr num-lst))
            (list= char=?
                   (list-head num-lst chunk-size)
                   (list-tail num-lst chunk-size))))))

(define* (is-invalid-extented? n
                               #:optional (log #f))
  "Checks if N is made only of some sequence of digits repeated *at least* twice."
  (let* ((n-lst (string->list (number->string n)))
         (n-len (length n-lst)))
    (cond
      ((= n-len 2)
       (apply char=? n-lst))
      ((apply char=? n-lst)
       #t)
      ((is-invalid? n)
       #t)
      ((even? n-len)
       (cycle-ext-invalidator n
                              (first-n n-lst 2))
       (cycle-ext-invalidator n
                              (first-n n-lst 3)))
      (else #f))))

(define (cycle-ext-invalidator n seq)
  (if (not (valid-seq-len? n seq)) #f
      (let ((res (check-seq n seq)))
        (if res #t
            (cycle-ext-invalidator n
                                   (get-next n seq))))))

(define (get-next n seq)
  (let* ((n-lst (string->list (number->string n)))
         (seq-len (string-length (number->string seq))))
    (first-n n-lst
             (+ seq-len 2))))

(define (first-n n-lst k)
  (let ((lst (list-head n-lst k)))
    (string->number (list->string lst))))

(define (valid-seq-len? n seq)
  "SEQ has a valid length for `check-seq`."
  (letrec* ((n-len (string-length (number->string n)))
            (seq-len (string-length (number->string seq)))
            (checker (lambda (x)
                       (<= seq-len
                           (- (quotient n-len 2) x)))))
    (if (odd? seq-len)
        (checker 1)
        (checker 2))))

(define (check-seq n seq)
  "Checks if SEQ could be a valid sequence for N.
It assumes simple cases like 111111 (all equal) and 123123 (sequence mirrored)
get handled somewhere else."
  (= n
     (gen-candidate n seq)))

(define (gen-candidate n seq)
  "Repeats SEQ the required times in order to match the length of N."
  (let* ((samp-len (string-length (number->string n)))
         (seq-str (number->string seq))
         (seq-len (string-length seq-str))
         (rep (quotient samp-len seq-len)))
    (string->number (string-concatenate (make-list rep seq-str)))))

(define* (invalid-ids start finish invalidator
                      #:optional (log #f))
  (let loop
    ((ns start)
     (invalids '()))
    (if (> ns finish)
        (begin
          (when log
            (format #t "~s-~s: ~s~%" start finish invalids)) invalids)
        (if (invalidator ns)
            (loop (+ 1 ns)
                  (cons ns invalids))
            (loop (+ 1 ns) invalids)))))

(define* (main-logic in invalidator
                     #:optional (log #f))
  (let loop
    ((rs (ranges in))
     (invalids '()))
    (if (null? rs)
        (apply +
               (concatenate invalids))
        (let* ((curr (string-split (car rs) #\-))
               (start (string->number (car curr)))
               (finish (string->number (cadr curr))))
          (loop (cdr rs)
                (cons (invalid-ids start finish invalidator log) invalids))))))

(define (part1 in)
  (main-logic in is-invalid?))

(define (part2 in)
  (main-logic in is-invalid-extented?))
