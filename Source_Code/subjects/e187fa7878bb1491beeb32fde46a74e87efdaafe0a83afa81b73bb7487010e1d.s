# ------------------------------------------------------------------
# probe: 1 if the signed word array is nondecreasing, else 0
#   in : $a0 = base address of read-only word array
#        $a1 = length (0 .. 16)
#   out : $v0 = low 32 result bits (1 = nondecreasing, 0 = violation)
#   uses only caller-saved registers ($v0, $t0-$t5), so $s0-$s7,
#   $fp, $gp and $sp (already 8-byte aligned on entry) are untouched.
# ------------------------------------------------------------------
probe:
        li      $v0, 1                  # assume nondecreasing
        slti    $t2, $a1, 2             # length < 2 ?
        bne     $t2, $zero, p_ret       # 0 or 1 element: trivially sorted
        nop

        move    $t0, $a0                # $t0 = pointer to previous element
        lw      $t1, 0($t0)             # $t1 = previous element
        addi    $t3, $a1, -1            # $t3 = number of comparisons (n-1)

p_loop:
        addi    $t0, $t0, 4             # advance to next element
        lw      $t4, 0($t0)             # $t4 = current element
        slt     $t5, $t4, $t1           # $t5 = 1 if current < previous
        beq     $t5, $zero, p_next      # ordered so far, keep going
        nop

        li      $v0, 0                  # violation: not nondecreasing
        j       p_ret
        nop

p_next:
        move    $t1, $t4                # previous = current
        addi    $t3, $t3, -1            # one fewer comparison
        bne     $t3, $zero, p_loop
        nop

p_ret:
        jr      $ra                     # return to caller
        nop