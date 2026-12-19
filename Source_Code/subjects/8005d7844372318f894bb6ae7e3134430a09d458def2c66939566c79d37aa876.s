probe:
    subu    $sp, $sp, 16
    sw      $ra, 12($sp)
    sw      $a0, 8($sp)

    # Compute abs(x) in $t0
    li      $t1, 0
    slt     $t2, $t1, $a0          # $t2 = 1 if 0 < x
    nop
    beq     $t2, $zero, p_abs_done
    nop
    move    $t0, $a0
    j       p_extract
    nop
p_abs_done:
    subu    $t0, $zero, $a0        # $t0 = -x

p_extract:
    li      $s0, 0                 # running sum
    li      $s1, 1                 # sign: +1 or -1
    li      $s2, 10                # divisor

p_loop:
    beq     $t0, $zero, p_done
    nop
    # digit = abs(x) % 10
    div     $t0, $s2
    mfhi    $t3                    # $t3 = digit
    nop
    div     $t0, $s2
    mflo    $t0                    # $t0 = abs(x) / 10
    nop

    # sum += sign * digit
    mul     $t4, $s1, $t3
    nop
    addu    $s0, $s0, $t4

    # sign = -sign
    subu    $s1, $zero, $s1
    nop

    j       p_loop
    nop

p_done:
    move    $v0, $s0

    lw      $ra, 12($sp)
    addiu   $sp, $sp, 16
    jr      $ra
    nop