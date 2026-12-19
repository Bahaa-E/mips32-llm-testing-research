probe:
# ------------------------------------------------------------------
# $a0 = base address of read-only word array
# $a1 = element count (0..16)
# $v0 = 1  if a[0] <= a[1] <= ... <= a[n-1]  (signed comparison)
# $v0 = 0  otherwise
#
# Uses only caller-saved temporaries ($t0-$t4, $a0, $v0).
# $s0-$s7, $fp, $gp, $ra and $sp are never modified, so the
# 8-byte-aligned stack and the caller return path stay intact.
# ------------------------------------------------------------------

        li      $v0, 1                  # tentatively nondecreasing
        sll     $t0, $a1, 2             # byte size = n * 4
        add     $t1, $a0, $t0           # one-past-the-end address
        beq     $t0, $zero, p_probe_ret # n == 0 -> trivially sorted
        nop

        lw      $t2, 0($a0)             # previous element
        addiu   $a0, $a0, 4             # step to element index 1

p_probe_loop:
        beq     $a0, $t1, p_probe_ret   # all elements consumed
        nop

        lw      $t3, 0($a0)             # current element
        slt     $t4, $t3, $t2           # signed: current < previous ?
        bne     $t4, $zero, p_probe_zero
        nop

        move    $t2, $t3                # previous = current
        j       p_probe_loop
        nop

p_probe_ret:
        jr      $ra                     # $v0 already holds 1
        nop

p_probe_zero:
        li      $v0, 0                  # order violated
        jr      $ra
        nop