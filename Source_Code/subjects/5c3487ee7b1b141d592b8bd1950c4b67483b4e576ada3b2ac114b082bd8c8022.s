# ------------------------------------------------------------------
# probe: count the indices i (0 <= i < $a2) for which A[i] == B[i]
#
#   $a0 = base of first  word array (read-only)
#   $a1 = base of second word array (read-only)
#   $a2 = common element count (0 .. 16)
#
#   returns: $v0 = low 32 bits of the number of matching words
#
# Clobbers only caller-saved registers ($a0-$a2, $t0-$t1).
# $s0-$s7, $fp, $gp, $ra and $sp are left untouched, so the
# 8-byte-aligned stack and the caller return path are preserved.
# Every control transfer is followed by an explicit nop.
# ------------------------------------------------------------------
probe:
        addu    $v0, $zero, $zero        # running match count = 0

        bne     $a2, $zero, p_loop       # length 0 -> nothing to compare
        nop
        jr      $ra                      # empty arrays: result is 0
        nop

p_loop:
        lw      $t0, 0($a0)              # A[i]
        lw      $t1, 0($a1)              # B[i]
        addiu   $a0, $a0, 4              # advance first  base pointer
        addiu   $a1, $a1, 4              # advance second base pointer
        addiu   $a2, $a2, -1             # one element fewer remaining

        beq     $t0, $t1, p_same         # words equal?
        nop

p_next:
        bne     $a2, $zero, p_loop       # more elements left?
        nop
        jr      $ra                      # done: count already in $v0
        nop

p_same:
        addiu   $v0, $v0, 1              # count this matching index
        b       p_next                   # continue the scan
        nop