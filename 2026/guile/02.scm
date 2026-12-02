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
  (if (= a b)
      (hash-count (const #t) lookup)
      (let ((len (hash-count (const #t) lookup)))
        (modulo (- b a) len))))

(define (traverse movements)
  (let loop
    ((curr-pos (car pattern))
     (movs movements)
     (mov-count 0))
    (if (null-list? movs) mov-count
        (let* ((next-pos (string->symbol (string (car movs))))
               (pos-val (hashq-ref lookup curr-pos))
               (next-val (hashq-ref lookup next-pos))
               (distance (get-distance pos-val next-val)))
          (loop next-pos
                (cdr movs)
                (+ mov-count distance))))))

(define (part1 input)
  (traverse (string->list input)))

#;(format #t "Part 1: ~a~%"
        (part1 real-input))
