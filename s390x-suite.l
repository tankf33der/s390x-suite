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
         (call './v '-version '-v) )
      (ok "recompile")
      (fatal "recompile") ) )
(de suite ()
   (let Start "/home/mpech/v/vlib/builtin/"
      (cd Start)
      (let Dir (pwd)
         (recur (Dir)
            (for F (dir Dir)
               (let (Path (pack Dir "/" F)
                  C (chop Path) Task (pack (tail (- (length Start)) C)) )
                     (cond
                        ((=T (car (info Path)))
                           (recurse Path) )
                        ((match '`(chop "@_test.v") (chop F))
                           (if (call '/root/v-testme/v 'test Path)
                              (ok Task)
                              (fatal Task) ) ) ) ) ) ) ) ) )
(de main ()
   (protection)
   (setq *RC "~/.pil/s390x-suite")
   (unless (info *RC)
      (rc *RC 'last NIL) )
   # Global state are two vars
   (let (*Hash "CONNECTION?"  *Res)
      (catch 'exit
            (and
               (getstate)        # + connection check
               (found?)          # throw 'exit, total silent stop
               (recompile)
               (ok "---------")
               # never fallthru
               # always finish and collects all tests
               (suite)
            )
      )
      (rc *RC 'last *Hash)
      (call 'rm '-rf '/home/root/v-testme)

   )
   (bye)
)
