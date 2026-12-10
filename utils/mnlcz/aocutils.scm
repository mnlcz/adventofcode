(define-module (mnlcz aocutils)
  #:use-module (ice-9 textual-ports)
  #:export (char->sym get-real-input
                      ht->alist
                      ht->keys
                      ht->string
                      ht->values
                      sym->char)
  #:export (define*-logged))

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

(define* (ht->string ht
                     #:optional (key-referencer hash-ref))
  "Converts HT to a string for printing."
  (let loop
    ((ks (ht->keys ht))
     (acc '()))
    (if (null? ks)
        (string-join acc "\n"
                     'suffix)
        (let* ((curr-k (car ks))
               (curr-v (key-referencer ht curr-k))
               (str (format #f "[~s]: ~s" curr-k curr-v)))
          (loop (cdr ks)
                (cons str acc))))))

(define (ht->values ht)
  "Convert HT to a list of its values."
  (hash-map->list (lambda (k v)
                    v) ht))

(define (sym->char sym)
  "Makes a character out of SYM."
  (string-ref (symbol->string sym) 0))

;;; LOGGING
(define-syntax define*-logged
  (lambda (stx)
    (syntax-case stx
                 ()
                 ;; Clause 1: With a docstring
                 ((_ (name args ...) docstring body1 body ...)
                  (with-syntax ((log-id (datum->syntax (syntax name)
                                                       'log)))
                               (syntax (define* (name args ...
                                                      #:optional (log-id #f))
                                         docstring
                                         (when log-id
                                           (format #t "[LOG] ~a~%"
                                                   'name)) body1 body ...))))

                 ;; Clause 2: Without a docstring
                 ((_ (name args ...) body ...)
                  (with-syntax ((log-id (datum->syntax (syntax name)
                                                       'log)))
                               (syntax (define* (name args ...
                                                      #:optional (log-id #f))
                                         (when log-id
                                           (format #t "[LOG] ~a~%"
                                                   'name)) body ...)))))))
