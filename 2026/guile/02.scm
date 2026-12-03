(add-to-load-path (let ((cwd (basename (getcwd))))
                    (cond
                      ((string=? cwd "adventofcode")
                       (string-append (getcwd) "/utils"))
                      ((string=? cwd "guile")
                       (string-append (getcwd) "/../../utils"))
                      (else (exit 1)))))

(use-modules (ice-9 format)
             (mnlcz aocutils)
             (srfi srfi-1))

(define real-input
  (string-trim-both (get-real-input "2026" "2")))

(define pattern
  (circular-list 'r
                 'o
                 'y
                 'g
                 'b
                 'v))

(define lookup
  (make-hash-table))
(hashq-set! lookup
            'r 0)
(hashq-set! lookup
            'o 1)
(hashq-set! lookup
            'y 2)
(hashq-set! lookup
            'g 3)
(hashq-set! lookup
            'b 4)
(hashq-set! lookup
            'v 5)

(define (get-distance a b)
  "Gets the distance between the two symbols in the pattern, wrapping when
required."
  (if (= a b)
      (hash-count (const #t) lookup)
      (let ((len (hash-count (const #t) lookup)))
        (modulo (- b a) len))))

(define (get-occurrences input)
  (let loop
    ((occs '((r . 0) (o . 0)
             (y . 0)
             (g . 0)
             (b . 0)
             (v . 0)))
     (chars input))
    (if (null-list? chars) occs
        (let* ((curr-sym (char->sym (car chars)))
               (next-occs (map (lambda (pair)
                                 (if (eqv? (car pair) curr-sym)
                                     (cons (car pair)
                                           (+ (cdr pair) 1)) pair)) occs)))
          (loop next-occs
                (cdr chars))))))

(define (get-available-movs occs)
  "Filters out OCCS elements with 0 as value."
  (filter (lambda (kv)
            (> (cdr kv) 0)) occs))

(define (get-best-move start available-movs)
  "Given a starting position (sym) and an alist of AVAILABLE-MOVS, returns an
alist containing the best possible move and its distance from START."
  (let loop
    ((best -1)
     (best-dst -1)
     (movs (map (lambda (kv)
                  (car kv)) available-movs)))
    (if (null-list? movs) best
        (let* ((start-val (hashq-ref lookup start))
               (curr-val (hashq-ref lookup
                                    (car movs)))
               (dst (get-distance start-val curr-val)))
          (if (> dst best-dst)
              (loop (car movs) dst
                    (cdr movs))
              (loop best best-dst
                    (cdr movs)))))))

(define (get-upd-movs available-movs to-reduce)
  "Reduce by 1 the count of TO-REDUCE (sym) in AVAILABLE-MOVS.  Filtering when
count reaches 0."
  (let ((reduced (map (lambda (pair)
                        (if (eqv? (car pair) to-reduce)
                            (cons (car pair)
                                  (- (cdr pair) 1)) pair)) available-movs)))
    (get-available-movs reduced)))

(define (rearrange input)
  (let* ((occs (get-occurrences input))
         (av-movs (get-available-movs occs))
         ;; Always `r'?  Otherwise `(car input)'.
         (first #\r))
    (let loop
      ((new-movs (list first))
       (availables (get-upd-movs av-movs
                                 (char->sym first)))
       (curr-mov first))
      (if (null-list? availables)
          (reverse new-movs)
          (let* ((curr-mov-sym (char->sym curr-mov))
                 (curr-best-mov (get-best-move curr-mov-sym availables)))
            (loop (cons (sym->char curr-best-mov) new-movs)
                  (get-upd-movs availables curr-best-mov)
                  (sym->char curr-best-mov)))))))

(define (traverse movements)
  "Traverses the pattern using the MOVEMENTS rules, counts steps."
  (let loop
    ((curr-pos (car pattern))
     (movs movements)
     (mov-count 0))
    (if (null-list? movs) mov-count
        (let* ((next-pos (char->sym (car movs)))
               (pos-val (hashq-ref lookup curr-pos))
               (next-val (hashq-ref lookup next-pos))
               (distance (get-distance pos-val next-val)))
          (loop next-pos
                (cdr movs)
                (+ mov-count distance))))))

(define (part1 input)
  (traverse (string->list input)))

(define (part2 input)
  (let* ((processed-input (string->list input))
         (rearranged (rearrange processed-input)))
    (traverse rearranged)))

(format #t "Part 1: ~a~%"
        (part1 real-input))
(format #t "Part 2: ~a~%"
        (part2 real-input))
