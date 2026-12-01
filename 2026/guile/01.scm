(add-to-load-path (let ((cwd (basename (getcwd))))
                    (cond
                      ((string=? cwd "adventofcode")
                       (string-append (getcwd) "/utils"))
                      ((string=? cwd "guile")
                       (string-append (getcwd) "/../../utils"))
                      (else (exit 1)))))

(use-modules (mnlcz aocutils)
             (ice-9 format)
             (srfi srfi-1))

(define sample
  "57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76")

(define real-input
  (get-real-input "2026" "1"))

(define (get-occurrences in)
  "Build an alist containing IN's ``value . count''."
  (let* ((lines (string-split in #\newline))
         (alist (fold (lambda (curr acc)
                        (let ((v (assoc-ref acc curr)))
                          (assoc-set! acc curr
                                      (if v
                                          (+ v 1) 1))))
                      '() lines)))
    (filter (lambda (kv)
              (not (string-null? (car kv)))) alist)))

(define (sorted-occ input)
  "Sort INPUT alist by value, where greater go first."
  (sort-list (get-occurrences input)
             (lambda (a b)
               (> (cdr a)
                  (cdr b)))))

(define (part1 input)
  "Multiply the first 3 keys of the ``value . count'' (sorted by count) alist."
  (let loop
    ((n 0)
     (occs (sorted-occ input))
     (result 1))
    (if (> n 2) result
        (let* ((curr (car occs))
               (curr-k (string->number (car curr))))
          (loop (+ n 1)
                (cdr occs)
                (* result curr-k))))))

(define (part2 input)
  "Same as part 1 but with reversed sorted alist (least frequents first)."
  (let loop
    ((n 0)
     (occs (reverse (sorted-occ input)))
     (result 1))
    (if (> n 2) result
        (let* ((curr (car occs))
               (curr-k (string->number (car curr))))
          (loop (+ n 1)
                (cdr occs)
                (* result curr-k))))))

(format #t "Part 1: ~a~%"
        (part1 real-input))
(format #t "Part 2: ~a~%"
        (part2 real-input))
