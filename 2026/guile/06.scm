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
  (string-trim-both (get-real-input "2026" "6")))

(define sample1
  "7-8\n6-9,8\n1-4,6\n5-7,6,2\n9-2,4\n3-1\n8-3")

(define (upd-ht ht k v)
  "Given a HT, if the Key doesn't exist, create it with a value of a list
containing Value.  If the key exist and its value doesn't contain V, add it."
  (if (not (hash-ref ht k))
      (hash-set! ht k
                 (list v))
      (let ((k-val (hash-ref ht k)))
        (unless (member v k-val)
          (hash-set! ht k
                     (cons v k-val))))))

(define*-logged (handle-conns ht line)
 "Given a HT and a LINE showing a connection instruction, update the hashtable
to represent that rule applied."
 (let* ((parts (string-split line #\,))
        (main-conn (string-split (car parts) #\-))
        (from (car main-conn))
        (to (cadr main-conn))
        (extra-conns (cdr parts)))
   (when log
     (format #t
             "parts: ~s~%main-conn: ~a~%from: ~a~%to: ~a~%extras: ~a~%~%"
             parts
             main-conn
             from
             to
             extra-conns))
   (upd-ht ht from to)
   (upd-ht ht to from)
   (for-each (lambda (c)
               (upd-ht ht from c)
               (upd-ht ht c from)) extra-conns)))

(define (get-edges ht)
  "Given a HT containing the nodes and their connections, return the nodes that
are edges (< 4 neighbors)."
  (let ((keys (ht->keys ht)))
    (filter (lambda (k)
              (let ((values (hash-ref ht k)))
                (< (length values) 4))) keys)))

(define (multi-src-bfs adj-ht starts)
  "Traverse the graph defined by ADJ-HT, starting from the STARTS nodes,
tracking the visited nodes and the distances."
  (let ((dist (make-hash-table)))
    ;; Mark the starting nodes as visited with distance 0.
    (for-each (lambda (s)
                (hash-set! dist s 0)) starts)
    ;; Two lists to emulate O(1) FIFO, since `cons' O(1) but `append' O(n).
    (let loop
      ((front starts)
       (back '()))
      (cond
        ;; If both lists are empty, bfs finished.
        ((and (null? front)
              (null? back))
         dist)
        ;; If front is empty but back isn't, rebuild front with the appropriate
        ;; order.
        ((null? front)
         (loop (reverse back)
               '()))
        ;; Process front.
        (else (let* ((curr (car front))
                     (d (hash-ref dist curr))
                     (nbrs (hash-ref adj-ht curr
                                     '())))
                ;; Process neighbors to track unvisited ones into dist and back.
                (let nbr-loop
                  ((ns nbrs)
                   (new-back back))
                  (if (null? ns)
                      (loop (cdr front) new-back)
                      (let ((nxt (car ns)))
                        (if (hash-ref dist nxt)
                            ;; already visited
                            (nbr-loop (cdr ns) new-back)
                            (begin
                              (hash-set! dist nxt
                                         (+ d 1))
                              (nbr-loop (cdr ns)
                                        (cons nxt new-back)))))))))))))

(define (get-center dist-ht)
  "Given the DIST-HT obtained from the multi source BFS, get the node that
corresponds to the center (the key with the highest value)."
  (let ((center (hash-fold (lambda (k v acc)
                             (cond
                               ((not acc)
                                (cons k v))
                               ((> v
                                   (cdr acc))
                                (cons k v))
                               (else acc))) #f dist-ht)))
    (and center
         (car center))))

(define*-logged (part1 input)
 "Given the connection instructions via INPUT, find the light that's at the
middle.
Summary:
  - Build a hashtable containing: Light -> (connections...)
  - From the hashtable, get the lights (nodes) that are edges (< 4 connections).
  - Use multi-source BFS to walk the lights, tracking the visited and their
distance.
  - The deepest node (light) corresponds to the one in the middle."
 (let* ((lines (string-split input #\newline))
        (ht (make-hash-table (length lines))))
   (for-each (lambda (l)
               (handle-conns ht l)) lines)
   (let* ((edges (get-edges ht))
          (bfs-result (multi-src-bfs ht edges)))
     (when log
       (format #t "GRAPH-HT:~%~a~%EDGES: ~a~%~%DIST-HT:~%~a~%"
               (ht->string ht) edges
               (ht->string bfs-result)))
     (get-center bfs-result))))
