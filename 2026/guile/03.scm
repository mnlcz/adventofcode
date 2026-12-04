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
  (string-trim-both (get-real-input "2026" "3")))

(define sample1
  "#...#\n.....\n.....\n.....\n#...#")
(define sample2
  ".#..#\n.....\n.....\n.#..#\n.....")
(define sample3
  ".....\n.....\n.##..\n.##..\n.....")
(define sample4
  "#.###\n.##.#\n##.##\n.#.#.\n.##.#")
(define sample5
  "#..#\n.##.\n.##.\n#..#")
(define sample9
  "#.#.#\n.....\n#.#.#\n.....\n#.#.#")
(define sample10
  "#####\n#####\n#####\n#####\n#####\n")

(define (tree-idxs line)
  "Given a string LINE, return the indexes where the trees are."
  (let loop
    ((chrs (string->list line))
     (idxs '())
     (n 0))
    (if (null-list? chrs)
        (reverse idxs)
        (let ((curr (car chrs)))
          (if (char=? curr #\#)
              (loop (cdr chrs)
                    (cons n idxs)
                    (+ n 1))
              (loop (cdr chrs) idxs
                    (+ n 1)))))))

(define (all-idxs input)
  "Given an INPUT string, return a list of indexes where the trees are on each
line."
  (let loop
    ((lines (string-split input #\newline))
     (idxs '()))
    (if (null-list? lines)
        (reverse idxs)
        (let ((curr-line (car lines)))
          (loop (cdr lines)
                (cons (tree-idxs curr-line) idxs))))))

(define (add-idxs-to-ht ht idx line-num)
  (let ((v (hashq-ref ht idx)))
    (if v
        (hashq-set! ht idx
                    (cons line-num v))
        (hashq-set! ht idx
                    (list line-num)))))

(define (build-idx-ht input)
  "Given the INPUT map, build a hash table where: key=index; value=lines that
have it."
  (define ht
    (make-hash-table))
  (let loop
    ((lines (string-split input #\newline))
     (ln 0))
    (if (null-list? lines) ht
        (let* ((line (car lines))
               (idxs (tree-idxs line)))
          (for-each (lambda (idx)
                      (add-idxs-to-ht ht idx ln)) idxs)
          (loop (cdr lines)
                (+ ln 1))))))

(define (build-ln-ht input)
  "Given the INPUT map, build a hash table where: key=line number; value=trees
idxs in that line."
  (define ht
    (make-hash-table))
  (let loop
    ((lines (string-split input #\newline))
     (ln 0))
    (if (null-list? lines) ht
        (let* ((line (car lines))
               (idxs (tree-idxs line)))
          (hashq-set! ht ln idxs)
          (loop (cdr lines)
                (+ ln 1))))))

(define (find-posible-vertex idx-ht curr-idx ln)
  "Given the IDX-HT, CURR-IDX and the LN (line number), return the possible
lines that contain the vertex candidates, excluding the current LN."
  (let ((candidates (hashq-ref idx-ht curr-idx)))
    (delete ln candidates)))

(define (possible-square? ln-ht curr-idx curr-ln candidate-ln)
  "Validate if the CANDIDATE-LN for CURR-IDX in CURR-LN can form a square."
  (let* ((curr-line-trees (hashq-ref ln-ht curr-ln))
         (candidate-line-trees (hashq-ref ln-ht candidate-ln))
         (distance (abs (- curr-ln candidate-ln)))
         (obj (+ curr-idx distance)))
    (and (member obj curr-line-trees)
         (member obj candidate-line-trees))))

(define (part1 input)
  "Build two hash tables, one containing [line number -> trees], the other
having [tree-idx -> lines where present].  Iterate over a list where each item
is another list containing the idxs of the trees on that line.  On each of those
items (tree-idx):
  - Find the candidates lines to form vertex 1 (same tree-idx, different line).
  - On each of the candidate lines, check if they have the necessary tree-idxs
to form a square.
  - If true, increase the counter."
  (let ((ln-ht (build-ln-ht input))
        (idx-ht (build-idx-ht input)))
    (let loop
      ((to-iter (all-idxs input))
       (ln 0)
       (counter 0))
      (if (null-list? to-iter)
          (/ counter 2)
          (let inner
            ((line (car to-iter))
             (inn-counter 0))
            (if (null-list? line)
                (loop (cdr to-iter)
                      (+ ln 1)
                      (+ counter inn-counter))
                (let* ((curr-idx (car line))
                       (candidates (find-posible-vertex idx-ht curr-idx ln)))
                  (for-each (lambda (c)
                              (if (possible-square? ln-ht curr-idx ln c)
                                  (set! inn-counter
                                        (+ inn-counter 1)))) candidates)
                  (inner (cdr line) inn-counter))))))))
