#!/usr/bin/env pil
(de protection ()
   (let C 0
      (in '(pgrep -f s390x-suite.l)
         (while (line)
            (inc 'C) ) )
      (when (>= C 2) (bye)) ) )
(de ok (S)
   (push '*Res (cons 0 S)) )
(de fatal (S)
   (nil (push '*Res (cons 1 S))) )
(de fatal? ()
   (if (fully '((L) (=0 (car L))) *Res)
      "-OK"
      "-FATAL" ) )
(de found? ()
   (t
      (when (and (not *Dbg) (= *Hash (rc *RC 'last)))
         (throw 'exit) ) ) )
(de getstate ()
   (if
      (and
         (connect "github.com" 443)
         (in '(git ls-remote https://github.com/vlang/v.git HEAD)
            (setq *Hash (read)) )
         (== (length *Hash) 40) )
      (ok "get state")
      (fatal "get state") ) )
(de found? ()
   (t
      (when (and (not *Dbg) (= *Hash (rc *RC 'last)))
         (throw 'exit) ) ) )
(de recompile ()
   (if
      (and
         (cd "/root")
         (call 'git 'clone 'https://github.com/vlang/v 'v-testme)
         (cd "/root/v-testme")
         (call 'make)
         (call './v '-version '-v)
      )
      (ok "recompile")
      (fatal "recompile") ) )
(de main ()
   (protection)
   (setq *RC "~/.pil/s390x-suite")
   (unless (info *RC)
      (rc *RC 'last NIL) )
   # Global state are two vars
   (let (*Res NIL  *Hash "CONNECTION")
      (catch 'exit
            (and
               (getstate)        # + connection check
               (found?)          # throw 'exit, total silent stop
               (recompile)
            )
            (when (== "-OK" (fatal?))
                (rc *RC 'last *Hash) )
      )
      (println *Res)
      (call 'rm '-rf '/home/root/v-testme)

   )
   (bye)
)
