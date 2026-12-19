probe:
# ------------------------------------------------------------------
# probe : count adjacent pairs whose signs are strictly opposite
#   in  : $a0 = base address of read-only word array
#         $a1 = length (0 .. 16)
#   out : $v0 = low 32 bits of the pair count
#
# A pair (a[i], a[i+1]) is counted only when one element is > 0 and
# the other is < 0; a zero element never participates.
#
# Clobbers only caller-saved $t0-$t8 and $v0.
# $s0-$s7, $fp, $gp, $sp and $ra are left untouched, so the
# 8-byte-aligned stack and the caller return path are preserved.
# ------------------------------------------------------------------
        li      $v0, 0                   # running count = 0
        slti    $t2, $a1, 2              # length < 2  ->  no adjacent pair
        bne     $t2, $zero, p_ret        # nothing to scan
        nop                              # branch delay slot

        sll     $t0, $a1, 2              # byte size = 4 * length
        addu    $t0, $a0, $t0            # p_end = base + 4*length
        addiu   $t1, $a0, 4              # p = &a[1]  (second member of pair)

p_loop:
        lw      $t3, -4($t1)             # left  element a[i-1]
        lw      $t4, 0($t1)              # right element a[i]

        slt     $t5, $zero, $t3          # left  > 0 ?
        slt     $t6, $t3, $zero          # left  < 0 ?
        slt     $t7, $zero, $t4          # right > 0 ?
        slt     $t8, $t4, $zero          # right < 0 ?

        and     $t5, $t5, $t8            # (+ , -) pattern
        and     $t6, $t6, $t7            # (- , +) pattern
        or      $t5, $t5, $t6            # strictly opposite signs ?
        addu    $v0, $v0, $t5            # accumulate (max 15)

        addiu   $t1, $t1, 4              # advance to next pair
        bne     $t1, $t0, p_loop         # p != p_end ?
        nop                              # branch delay slot

p_ret:
        jr      $ra                      # return to caller
        nop                              # jump delay slot