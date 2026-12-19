probe:
# ------------------------------------------------------------------
# probe(base, n) -> number of adjacent pairs (a[i], a[i+1]) whose two
#                   elements have strictly opposite signs.
#                   A zero element takes part in no pair.
#   $a0 : read-only word array base
#   $a1 : element count, 0..16
#   $v0 : low 32 bits of the answer
#
# Only caller-saved $t0-$t8 and $v0 are written.  $s0-$s7, $fp, $gp,
# $ra and $sp are never touched, so the 8-byte-aligned stack and the
# caller return path are left exactly as they were found (no frame is
# needed: the array is at most 16 words and the loop is register based).
# ------------------------------------------------------------------
        li      $v0, 0                  # running count = 0
        slti    $t0, $a1, 2             # n < 2 ?  (no adjacent pair exists)
        bne     $t0, $zero, p_done      # yes -> answer stays 0
        nop                             # explicit delay-slot filler

        move    $t1, $a0                # $t1 -> &a[i-1]
        li      $t2, 1                  # i = 1

p_loop:
        lw      $t3, 0($t1)             # x = a[i-1]
        lw      $t4, 4($t1)             # y = a[i]

        srli    $t5, $t3, 31            # sign bit of x (1 => negative)
        srli    $t6, $t4, 31            # sign bit of y (1 => negative)
        xor     $t5, $t5, $t6           # 1 => the two signs differ

        sltu    $t7, $zero, $t3         # 1 => x != 0
        sltu    $t8, $zero, $t4         # 1 => y != 0
        and     $t7, $t7, $t8           # 1 => neither element is zero

        and     $t5, $t5, $t7           # 1 => strictly opposite signs
        add     $v0, $v0, $t5           # accumulate (max 15, no overflow)

        addi    $t1, $t1, 4             # advance to next pair
        addi    $t2, $t2, 1             # i++
        slt     $t0, $t2, $a1           # i < n ?
        bne     $t0, $zero, p_loop      # yes -> test next pair
        nop                             # explicit delay-slot filler

p_done:
        jr      $ra                     # return to caller
        nop                             # explicit delay-slot filler