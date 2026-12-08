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

;;; P1
(define sample1
  "rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???")

;;; P2
(define sample2
  "rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r")

(define real-input
  (string-trim-both (get-real-input "2026" "4")))

(define (chunks n lst)
  "Groups the elements of LST in N sized sublists."
  (let loop
    ((rest lst)
     (acc '()))
    (cond
      ((null? rest)
       (reverse acc))
      ((< (length rest) n)
       (reverse (cons rest acc)))
      (else (loop (drop rest n)
                  (cons (take rest n) acc))))))

(define (pad-chunked incomplete-chunks)
  "Fills the last sublist of INCOMPLETE-CHUNKS with _, so all sublists have the
same length."
  (let ((n (length (car incomplete-chunks))))
    (map (lambda (sub)
           (let ((len (length sub)))
             (if (< len n)
                 (append sub
                         (make-list (- n len) #\_)) sub))) incomplete-chunks)))

(define (chunk-ref chks k)
  "Gets the K index element of all the chunks in CHKS."
  (map (lambda (sub)
         (list-ref sub k)) chks))

(define (instruction-section? lst)
  "Given a LST containing the elements at a particular index of a chunk list,
check if a instruction section is possible.
A instruction section means that all elements in the list are or can be the same
color."
  ;; Situations:
  ;; 1. color, color...  => #f
  ;; 2. color, ?...      => #t
  ;; 3. color, _...      => #t
  ;; 4. ?, ?...          => #t
  ;; 5. ?, _...          => #t
  (let* ((uniqs (delete-duplicates lst char=?))
         (real-colors (remove (lambda (c)
                                (or (char=? c #\?)
                                    (char=? c #\_))) uniqs)))
    (or
     ;; case 4, 5
     (null-list? real-colors)
     ;; case 2, 3
     (= 1
        (length real-colors)))))

(define*-logged (instruction-cycle? color-chunks)
 "Check if the given COLOR-CHUNKS can form a valid instruction cycle."
 (let ((n (length (car color-chunks))))
   (let loop
     ((i 0)
      (res #t))
     (if (or (not res)
             (>= i n)) res
         (let* ((currs (chunk-ref color-chunks i))
                (section? (instruction-section? currs)))
           (when log
             (format #t "i: ~a~%comparing: ~a~%section?: ~a~%~%" i currs
                     section?))
           (loop (+ 1 i) section?))))))

(define*-logged (barcode-cost barcode)
 "Given a BARCODE, return the length of the smallest possible cycle that forms
a valid instruction list."
 (let ((colors (string->list barcode)))
   ;; Handle easy edgecases first (no colors/only 1 color)
   (if (<= (length (delete #\?
                           (delete-duplicates colors char=?))) 1) 1
       (let loop
         ((n 1)
          (cost 0)
          (cont? #t))
         (if (or (not cont?)
                 (> n
                    (string-length barcode))) cost
             (let* ((divs (chunks n colors)))
               (when log
                 (format #t "[NEW CHUNK]~%n: ~a~%chunks: ~a~%cost: ~a~%~%" n
                         divs cost))
               (if (instruction-cycle? (pad-chunked divs) log)
                   (loop (+ n 1)
                         (+ cost n) #f)
                   (loop (+ n 1) cost #t))))))))

(define*-logged (part1 input)
 "Summary:
  - Get a list of each barcode.
  - Start dividing the barcode characters in chunks starting from 1 and moving up.
  - If that division makes it possible to generate a cycle that fulfills the
barcode's restriction, that cycle's length ends up being the cost.
  - If that division of size N doesn't end up working, divide the original
barcode into chunks of size N+1, and re-try.
  - Add the cost of all barcodes to get the final result."
 (let loop
   ((barcodes (string-split input #\newline))
    (total-cost 0))
   (if (null-list? barcodes) total-cost
       (let* ((curr-barcode (car barcodes))
              (curr-cost (barcode-cost curr-barcode #f)))
         (when log
           (format #t "Current barcode: ~a~%Current cost: ~a~%~%" curr-barcode
                   curr-cost))
         (loop (cdr barcodes)
               (+ total-cost curr-cost))))))

(define (part2 input)
  (let ((barcode (string-delete #\newline input)))
    (barcode-cost barcode #f)))
