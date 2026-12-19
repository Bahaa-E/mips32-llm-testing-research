probe:
# ------------------------------------------------------------------
# probe($a0 = word-array base, $a1 = length 0..16) -> $v0
#
#   $v0 = max over all i < j of ( a[i] - a[j] ), clamped at 0
#         (0 when every difference is negative, or when n < 2)
#
#   Strategy: single pass.  Keep the running minimum of the prefix
#   a[0..j-1]; for each j the best pair ending at j is
#   prefixmin - a[j].  The answer never drops below 0.
#
#   Register discipline: only caller-saved temporaries $t0-$t8 are
#   used, so $s0-$s7, $fp and $gp are preserved automatically.
#   $sp is never touched, so the caller's 8-byte-aligned frame and
#   the return path through $ra are left exactly as found.
# ------------------------------------------------------------------

        li      $t0, 0              # $t0 = best  (seeded with 0 = the floor)
        slti    $t1, $a1, 2         # $t1 = 1 when length < 2 (no pair exists)
        bne     $t1, $zero, p_done  # length 0 or 1 -> answer stays 0
        nop                         # explicit delay-slot filler

        lw      $t2, 0($a0)         # $t2 = running minimum of a[0..j-1]
        li      $t3, 1              # $t3 = j = 1

p_loop:
        sll     $t4, $t3, 2         # $t4 = byte offset of a[j]
        add     $t5, $a0, $t4       # $t5 = &a[j]
        lw      $t6, 0($t5)         # $t6 = a[j]
        sub     $t7, $t2, $t6       # $t7 = prefixmin - a[j]  (candidate)

        slt     $t8, $t0, $t7       # $t8 = 1 when best < candidate
        beq     $t8, $zero, p_keepmin
        nop                         # explicit delay-slot filler
        move    $t0, $t7            # best = candidate

p_keepmin:
        slt     $t8, $t6, $t2       # $t8 = 1 when a[j] < running minimum
        beq     $t8, $zero, p_next
        nop                         # explicit delay-slot filler
        move    $t2, $t6            # running minimum = a[j]

p_next:
        addi    $t3, $t3, 1         # ++j
        slt     $t8, $t3, $a1       # $t8 = 1 while j < length
        bne     $t8, $zero, p_loop
        nop                         # explicit delay-slot filler

p_done:
        move    $v0, $t0            # low 32 bits of the result
        jr      $ra                 # return to caller
        nop                         # explicit delay-slot filler