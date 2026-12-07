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
  "#####\n#####\n#####\n#####\n#####")

;; Part2
;; Expected: 1
(define sample12
  ".#...\n....#\n.....\n#....\n...#.")
;; Expected: 1
(define sample13
  "..#..\n.....\n#...#\n.....\n..#..")
;; Expected: 1
(define sample14
  "....#..
.......
#......
.......
......#
.......
..#....")
;; Expected: 6
(define sample15
  "#..#..#
.......
.......
#..#..#
.......
.......
#..#..#")
;; Expected: 6
(define sample16
  "..#....
....#..
.#....#
...#...
#....#.
..#....
....#..")
;; Expected: 5
(define sample17
  "#.###\n.##.#\n##.##\n.#.#.\n.##.#")
;; Expected: 196
(define sample18
  "#######
#######
#######
#######
#######
#######
#######")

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

(define (build-tree-set input)
  "Given INPUT, return a hash table mapping (ln . idx) -> #t for every tree."
  (let ((ht (make-hash-table))
        (lines (string-split input #\newline)))
    (let row-loop
      ((ls lines)
       (ln 0))
      (unless (null? ls)
        (for-each (lambda (idx)
                    (hash-set! ht
                               (cons ln idx) #t))
                  (tree-idxs (car ls)))
        (row-loop (cdr ls)
                  (+ ln 1)))) ht))

(define (tree-at? tree-ht pt)
  (hash-ref tree-ht pt #f))

(define (all-tree-points input)
  "Return list of all (ln . idx) tree coordinates."
  (let ((lines (string-split input #\newline)))
    (let row-loop
      ((ls lines)
       (ln 0)
       (acc '()))
      (if (null? ls)
          (reverse acc)
          (let ((new-pts (map (lambda (idx)
                                (cons ln idx))
                              (tree-idxs (car ls)))))
            (row-loop (cdr ls)
                      (+ ln 1)
                      (append (reverse new-pts) acc)))))))

(define (square-from-edge? tree-ht p1 p2 perp-dr perp-dc)
  "Check if (p1 -> p2) with perpendicular step (perp-dr, perp-dc) forms a square."
  (let ((p3 (cons (+ (car p1) perp-dr)
                  (+ (cdr p1) perp-dc)))
        (p4 (cons (+ (car p2) perp-dr)
                  (+ (cdr p2) perp-dc))))
    (and (tree-at? tree-ht p3)
         (tree-at? tree-ht p4))))

(define (part1 input)
  "Not the best solution, but I got the idea fairly quickly.
Build two hash tables, one containing [line number -> trees], the other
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

(define (part2 input)
  "I spent days on this stupid solution.
Summary:
  - Build a ht mapping each tree's position to #t, for O(1) lookup.
  - Build a list of LN . IDX pairs for the trees.
  - Iterate all potential P1 (initial point).
  - Iterate again to pick P2 (second point, forming the first side P1-P2).
  - With P1 and P2, calculate the displacement (r2-r1, c2-c1) vector.
  - The perpendicular vector (-dc, dr) has the same length as the displacement
vector.
  - Pushing P1 and P2 along the perpendicular vector give the potential P3 and
P4.
  - If those P3 and P4 contain trees, a valid square is formed."
  (let ((tree-ht (build-tree-set input))
        (pts (all-tree-points input)))
    (let ((total (let outer
                   ((rest1 pts)
                    (cnt 0))
                   (if (null? rest1) cnt
                       (let* ((p1 (car rest1))
                              (r1 (car p1))
                              (c1 (cdr p1))
                              (sub-cnt (let inner
                                         ((rest2 pts)
                                          (in-cnt 0))
                                         (if (null? rest2) in-cnt
                                             (let ((p2 (car rest2)))
                                               (if (equal? p1 p2)
                                                   (inner (cdr rest2) in-cnt)
                                                   (let* ((dr (- (car p2) r1))
                                                          (dc (- (cdr p2) c1))
                                                          (s1 (if (square-from-edge?
                                                                   tree-ht p1
                                                                   p2
                                                                   (- dc) dr)
                                                                  1 0)))
                                                     (inner (cdr rest2)
                                                            (+ in-cnt s1)))))))))
                         (outer (cdr rest1)
                                (+ cnt sub-cnt)))))))
      (/ total 4))))
