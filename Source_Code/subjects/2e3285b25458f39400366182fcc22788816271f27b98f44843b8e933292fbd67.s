probe:
# ------------------------------------------------------------------
# probe($a0 = base of word array, $a1 = length 0..16)
#   returns $v0 = 1 if a[0] <= a[1] <= ... <= a[n-1] (signed),
#                 0 otherwise
#
# Only caller-saved temporaries ($t0-$t5, $v0) are used, so $s0-$s7,
# $fp and $gp are untouched.  The stack pointer is never modified, so
# the 8-byte-aligned frame and the return path via $ra are preserved.
# ------------------------------------------------------------------

        li      $t0, 0                  # i = 0
        addiu   $t1, $a1, -1            # last valid index = n-1
        blez    $t1, p_ret_one          # n == 0 or n == 1 -> sorted
        nop

p_loop:
        sll     $t2, $t0, 2             # i * 4
        add     $t2, $a0, $t2           # address of a[i]
        lw      $t3, 0($t2)             # a[i]
        lw      $t4, 4($t2)             # a[i+1]
        slt     $t5, $t4, $t3           # signed: a[i+1] < a[i] ?
        bne     $t5, $zero, p_ret_zero  # decrease found -> 0
        nop

        addiu   $t0, $t0, 1             # ++i
        blt     $t0, $t1, p_loop        # while i < n-1
        nop

p_ret_one:
        li      $v0, 1                  # nondecreasing
        jr      $ra
        nop

p_ret_zero:
        li      $v0, 0                  # decreasing pair seen
        jr      $ra
        nop