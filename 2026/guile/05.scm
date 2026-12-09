(add-to-load-path (let ((cwd (basename (getcwd))))
                    (cond
                      ((string=? cwd "adventofcode")
                       (string-append (getcwd) "/utils"))
                      ((string=? cwd "guile")
                       (string-append (getcwd) "/../../utils"))
                      (else (exit 1)))))

(use-modules (ice-9 format)
             (mnlcz aocutils)
             (srfi srfi-1)
             (srfi srfi-13))

(define real-input
  (string-trim-both (get-real-input "2026" "5")))

;;; P1
(define sample1
  "[9] [*9] [/2] [1->9] [oct] [bksp]")

(define (handle-btn-type button val)
  "Given the BUTTON string, get its type and apply the correct function."
  (let ((label (string-trim-both button
                                 (char-set #\[ #\]))))
    (cond
      ((string=? label "bksp")
       (btn-bksp val))
      ((string=? label "oct")
       (btn-oct val))
      ((string-contains label "->")
       (let* ((lst (string-split (string-delete #\> label) #\-))
              (a (car lst))
              (b (cadr lst)))
         (btn-replace val a b)))
      ((string-contains label "*")
       (let* ((lst (string-split label #\*))
              (k (cadr lst)))
         (btn-prod val k)))
      ((string-contains label "/")
       (let* ((lst (string-split label #\/))
              (k (cadr lst)))
         (btn-div val k)))
      (else (btn-append val label)))))

(define (btn-append val k)
  "Given VAL and the movement parameter K, both as a strings, return the new
string formed after appending K to VAL."
  (if (string=? val "0") k
      (string-append val k)))

(define (btn-prod val k)
  "Given VAL and the movement parameter K, both as strings, return the new
string formed after multiplying VAL and K."
  (let ((n-val (string->number val))
        (n-k (string->number k)))
    (number->string (* n-val n-k))))

(define (btn-div val k)
  "Given VAL and the movement parameter K, both as strings, return the new
string formed after dividing VAL and K (rounding down)."
  (let* ((n-val (string->number val))
         (n-k (string->number k))
         (res-n (quotient n-val n-k)))
    (number->string res-n)))

(define (btn-replace val a b)
  "Given VAL and two elements A and B, all as strings, replace the occurrences
of A in VAL to B.
BIG assumption: A and B would always be single digit strings."
  (let ((a-ch (car (string->list a)))
        (b-ch (car (string->list b))))
    (string-map (lambda (ch)
                  (if (char=? ch a-ch) b-ch ch)) val)))

(define (btn-oct val)
  "Given VAL, as a string, return its octal representation."
  (let ((val-num (string->number val 10)))
    (number->string val-num 8)))

(define (btn-bksp val)
  "Given VAL, as a string, return the resulting string after applying a
backspace."
  (let ((strlen (string-length val)))
    (if (= 1 strlen) "0"
        (string-take val
                     (- strlen 1)))))

(define (btn-get-firsts buttons)
  "Given a list of BUTTONS, return a list of the ones that can be the start of
the sequence.
Rules (knowing the starting value is 0): it cannot be:
  - [bksp]
  - [oct]
  - [*A]
  - [/A]
  - [A->B] WHERE A != 0
All those scenarios end up with a result of 0, not adding anything but wasting
one sequence count."
  (remove (lambda (btn)
            (or (string=? btn "[bksp]")
                (string=? btn "[oct]")
                (string-prefix? "[*" btn)
                (string-prefix? "[/" btn)
                (and (string-contains btn "->")
                     (not (string-prefix? "[0->" btn))))) buttons))

(define (btn-get-seconds all-buttons all-firsts)
  "Get all possible sequences of two buttons formed by ALL-BUTTONS, ensuring
they always start with the values of ALL-FIRSTS."
  (let loop
    ((seconds '())
     (firsts all-firsts))
    (if (null-list? firsts)
        ;; Flatten 1 lvl
        (concatenate seconds)
        (let ((curr-first (car firsts)))
          (let inner
            ((curr-subs all-buttons)
             (acc '()))
            (if (null-list? curr-subs)
                (loop (cons (helper-pairs->lists acc) seconds)
                      (cdr firsts))
                (let* ((curr-sub (car curr-subs))
                       (curr-pair (cons curr-first curr-sub)))
                  (inner (cdr curr-subs)
                         (cons curr-pair acc)))))))))

(define (btn-get-thirds all-buttons all-seconds)
  "Get all possible sequences of three buttons formed by ALL-BUTTONS, starting
with the 2-length sequences of ALL-SECONDS."
  (let loop
    ((thirds '())
     (seconds all-seconds))
    (if (null-list? seconds)
        ;; Flatten 1 lvl.  (((a b) (c d)) ((e f) (g h))) => ((a b) (c d) ...)
        (concatenate thirds)
        (let ((curr-2lst (car seconds)))
          (let inner
            ((last-btns all-buttons)
             (acc '()))
            (if (null-list? last-btns)
                (loop (cons acc thirds)
                      (cdr seconds))
                (let* ((curr-last (car last-btns))
                       (inner-acc (append curr-2lst
                                          (list curr-last))))
                  (inner (cdr last-btns)
                         (cons inner-acc acc)))))))))

(define (handle-btn-seq seq)
  "Given a SEQ of button presses, gets the final value after applying those
presses."
  (let loop
    ((val "0")
     (btns seq))
    (if (null-list? btns) val
        (let ((curr-btn (car btns)))
          (loop (handle-btn-type curr-btn val)
                (cdr btns))))))

(define (helper-pairs->lists pairs)
  (map (lambda (p)
         (list (car p)
               (cdr p))) pairs))

;;; P2
(define (valid-state? val)
  "Checks if VAL matches the digit constraint."
  (<= (string-length val) 4))

(define (collect-reachable buttons)
  (let ((seen (make-hash-table)))
    (hash-set! seen "0" #t)
    (let dfs
      ((frontier '("0")))
      (if (null? frontier) seen
          (let* ((curr (car frontier))
                 (rest (cdr frontier))
                 (next-states (let loop
                                ((btns buttons)
                                 (acc '()))
                                (if (null? btns) acc
                                    (let ((nxt (handle-btn-type (car btns)
                                                                curr)))
                                      (if (and (valid-state? nxt)
                                               (not (hash-ref seen nxt)))
                                          (begin
                                            (hash-set! seen nxt #t)
                                            (loop (cdr btns)
                                                  (cons nxt acc)))
                                          (loop (cdr btns) acc)))))))
            (dfs (append next-states rest)))))))

(define (part1 input)
  "Summary:
  - Build N-length sequences starting from 1 to 3.
  - Mix all the sequences and get the results.
  - Sum all the unique results of all sequences with <=3 length."
  (let* ((buttons (string-split input #\space))
         (firsts (btn-get-firsts buttons))
         (seconds (btn-get-seconds buttons firsts))
         (thirds (btn-get-thirds buttons seconds))
         (all-seqs (concatenate (list (list firsts) seconds thirds)))
         (all-res (map (lambda (seq)
                         (handle-btn-seq seq)) all-seqs)))
    (reduce + 0
            (map string->number
                 (delete-duplicates all-res)))))

(define (part2 input)
  "New implementation using graphs and DFS, it could work also for part 1.
Summary:
  - Define a hashtable that will contain the visited nodes (the values, in the
context of the problem).
  - Build a frontier list starting with the inital value 0, then filled with the
neighbors from the next step.
  - Traverse the nodes using the buttons, adding the newly discovered neighbors
that fulfil the digit constraint to the hashtable.
  - Keep traversing until there are no more nodes to visit.
  - The hashtable now contains all the unique (valid) nodes (values) as keys.
  - Sum all the keys to get the final result."
  (let* ((buttons (string-split input #\space))
         (reachable-ht (collect-reachable buttons))
         (all-res (ht->keys reachable-ht)))
    (reduce + 0
            (map string->number all-res))))
