(define-module (mnlcz aocutils)
  #:use-module (ice-9 textual-ports)
  #:export (char->sym get-real-input ht->alist ht->keys ht->values sym->char))

(define (char->sym ch)
  "Makes a symbol out of CH."
  (string->symbol (string ch)))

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
       (call-with-input-file (string-append (getcwd) "/../inputs/" day ".txt")
         get-string-all))
      (else (exit 1)))))

(define (ht->alist ht)
  "Convert HT to an alist, for easy printing."
  (hash-fold (lambda (k v acc)
               (cons (cons k v) acc))
             '() ht))

(define (ht->keys ht)
  "Convert HT to a list of its keys."
  (hash-map->list (lambda (k v)
                    k) ht))

(define (ht->values ht)
  "Convert HT to a list of its values."
  (hash-map->list (lambda (k v)
                    v) ht))

(define (sym->char sym)
  "Makes a character out of SYM."
  (string-ref (symbol->string sym) 0))
