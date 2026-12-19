# ---------------------------------------------------------------------
# probe : signed non-decreasing test
#   $a0 = base address of read-only word array
#   $a1 = element count, 0 <= n <= 16
#   $v0 = 1 if a[0] <= a[1] <= ... <= a[n-1] (signed compare), else 0
#
#   Only caller-saved temporaries ($t0-$t7) are clobbered.
#   $s0-$s7, $fp, $gp are never written.
#   $sp (8-byte aligned) and $ra are restored before returning.
# ---------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -8          # 8-byte aligned frame
        sw      $ra, 4($sp)           # save caller return path

        ori     $v0, $zero, 1         # default answer: nondecreasing
        slti    $t0, $a1, 2           # n <= 1 ?  (0 or 1 element)
        bne     $t0, $zero, p_probe_ret
        nop                           # delay slot

        lw      $t1, 0($a0)           # prev = a[0]
        addiu   $t2, $a0, 4           # p    = &a[1]
        addiu   $t3, $a1, -1          # n-1 adjacent pairs to check

p_probe_loop:
        lw      $t4, 0($t2)           # cur = *p
        slt     $t5, $t1, $t4         # prev < cur ?  (signed)
        beq     $t5, $zero, p_probe_false
        nop                           # delay slot
        move    $t1, $t4              # prev = cur
        addiu   $t2, $t2, 4           # advance to next word
        addiu   $t3, $t3, -1          # one fewer pair
        bne     $t3, $zero, p_probe_loop
        nop                           # delay slot

p_probe_ret:
        lw      $ra, 4($sp)           # restore return address
        addiu   $sp, $sp, 8           # restore 8-byte aligned stack
        jr      $ra
        nop                           # delay slot

p_probe_false:
        move    $v0, $zero            # result 0
        lw      $ra, 4($sp)           # restore return address
        addiu   $sp, $sp, 8           # restore 8-byte aligned stack
        jr      $ra
        nop                           # delay slot