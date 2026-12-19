probe:
# ------------------------------------------------------------------
# probe: $a0 = base address of word array, $a1 = length (0..16)
# returns $v0 = max(0, max over i<j of (a[i] - a[j]))
# i.e. the largest a[i]-a[j] with i<j, or 0 if every difference is
# negative or there is no pair at all.
#
# Only caller-saved temporaries ($t0-$t9) and $v0 are used, so
# $s0-$s7, $fp, $gp and $ra are untouched.  $sp is never modified,
# so the 8-byte-aligned caller stack frame is preserved exactly.
# ------------------------------------------------------------------
        li      $v0, 0                  # default result: zero
        slti    $t0, $a1, 2             # length < 2  ->  no pair exists
        bne     $t0, $zero, p_done      # nothing to compare
        nop

        move    $t1, $a0                # $t1 = array base
        li      $t2, 1                  # $t2 = j, first index with i<j

p_jloop:
        sll     $t3, $t2, 2             # byte offset of a[j]
        add     $t4, $t1, $t3
        lw      $t5, 0($t4)             # $t5 = a[j]
        li      $t6, 0                  # $t6 = i, scan from 0

p_iloop:
        sll     $t7, $t6, 2             # byte offset of a[i]
        add     $t8, $t1, $t7
        lw      $t9, 0($t8)             # $t9 = a[i]
        sub     $t0, $t9, $t5           # $t0 = a[i] - a[j]
        ble     $t0, $v0, p_next        # keep only strictly larger values
        nop
        move    $v0, $t0                # new best difference

p_next:
        addi    $t6, $t6, 1             # ++i
        blt     $t6, $t2, p_iloop       # while i < j
        nop

        addi    $t2, $t2, 1             # ++j
        blt     $t2, $a1, p_jloop       # while j < length
        nop

p_done:
        jr      $ra                     # return to caller
        nop