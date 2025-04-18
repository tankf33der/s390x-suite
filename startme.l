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
(de _task (Path Base)
   (cond
      ((= (car Path) (car Base))
         (_task (cdr Path) (cdr Base)) )
      (T (pack (cdr Path))) ) )
(de suite (Start)
   (let Dir Start
      (recur (Dir)
         (for F (dir Dir)
            (let Path (pack Dir "/" F)
               (cond
                  ((=T (car (info Path)))
                     (recurse Path) )
                     (recurse Path) )
                  # ((match '`(chop "@_test.v") (chop F))
                  ((match '`(chop "parse_test.v") (chop F))
                     (let Task (_task (chop Path) (chop Start))
                        (if (call '/root/v-testme/v 'test Path)
                           (ok Task)
                           (fatal Task) ) ) ) ) ) ) ) ) )
(de writelog ()
   (let
      (Base (pack "/root/" (last (date (date))))
         Report (pack Base (fatal?) ".txt") )
      (out Report
         (prinl "FATAL test(s) are:")
         (for L (filter '((L) (=1 (car L))) *Res)
            (prinl (cdr L)) ) )
      Report ) )
(de main ()
   (protection)
   (setq *RC "~/.pil/s390x-suite")
   (unless (info *RC)
      (rc *RC 'last NIL) )
   # Global state are two vars
   (let (*Hash "CONNECTION?"  *Res NIL)
      (catch 'exit
         (and
            (getstate)        # + connection check
            (found?)          # throw 'exit, total silent stop
            (recompile)
            # suite never fallthru
            # always finish and collects all tests for report(s)
            (suite "/root/v-testme/vlib/time/")
         )
         (rc *RC 'last *Hash)
         (mail
            "localhost"
            25
            "mpech@envs.net"
            "tankf33der@disroot.org"
            (pack "pulsar s390x: " (pack (head 7 (chop *Hash))) (fatal?))
            NIL
            (in (writelog) (echo))
         )

      ) # throw
         (call 'rm '-rf '/root/v-testme)
   )
   (bye)
)

(de mailme ()
         (mail
            "localhost"
            25
            "mpech@envs.net"
            "tankf33der@disroot.org"
            "pulsar s390x: "
            NIL
            (in "/root/a" (echo))
         )
      (bye)
)



