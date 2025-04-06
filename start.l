#!/usr/bin/env pil
(de protection ()
   (let C 0
      (in '(pgrep -f start.l)
         (while (line)
            (inc 'C) ) )
      (when (>= C 2) (bye)) ) )
(de ok (S)
   (push '*Res (cons 0 S)) )
(de fatal (S)
   (nil (push '*Res (cons 1 S))) )
(de getstate ()
   (if
      (and
         (connect "github.com" 443)
         (in '(git ls-remote https://github.com/vlang/v.git HEAD)
            (setq *Hash (read)) )
         (== (length *Hash) 40) )
      (ok "get state")
      (fatal "get state") ) )

(de main ()
   (protection)
   (setq *RC "~/.pil/s390x-suite")
   (unless (info *RC)
      (rc *RC 'last NIL) )
   # Global state are two vars
   (let (*Res NIL  *Hash "CONNECTION")
      (catch 'exit
            (and
               (getstate)     # + connection check
            )
      )

   )
