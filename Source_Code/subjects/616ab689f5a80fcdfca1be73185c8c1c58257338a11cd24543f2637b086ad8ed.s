# ------------------------------------------------------------------
# probe : carry-out of the unsigned 32-bit sum x + y
#
#   in   : $a0 = x   (32-bit word, unsigned)
#          $a1 = y   (32-bit word, unsigned)
#   out  : $v0 = low 32 result bits of (x + y)
#          $v1 = carry out of that sum, as 0 or 1
#
#   clobbers : $v0, $v1 only (caller-saved)
#   preserves: $s0-$s7, $fp, $gp, $ra, $sp (never written; the
#              8-byte-aligned stack is left exactly as received)
#   no syscalls, no I/O, no static data, no coprocessor use
# ------------------------------------------------------------------
probe:
        addu    $v0, $a0, $a1          # low 32 bits of x + y (wrap is fine, no trap)
        sltu    $v1, $v0, $a0          # unsigned wrap happened iff sum < x  -> carry 1
        # ($v1 is now strictly 0 or 1; $v0 holds the truncated 32-bit result)
        jr      $ra                    # return through the saved caller path
        nop                             # branch delay slot