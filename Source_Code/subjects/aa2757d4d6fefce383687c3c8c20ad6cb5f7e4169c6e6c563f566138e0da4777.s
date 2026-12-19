probe:
    subu    $sp, $sp, 16
    sw      $ra, 12($sp)
    sw      $s0, 8($sp)
    sw      $s1, 4($sp)
    sw      $s2, 0($sp)

    move    $s0, $a0
    move    $s1, $a1

    # abs(x)
    sra     $t0, $s0, 31
    xor     $s0, $s0, $t0
    subu    $s0, $t0, $s0

    # abs(y)
    sra     $t0, $s1, 31
    xor     $s1, $s1, $t0
    subu    $s1, $t0, $s1

    # gcd(0,0) = 0
    or      $t0, $s0, $s1
    beq     $t0, $zero, p_.ret_zero
     nop

p_.loop:
    # If y == 0, gcd is in x
    beq     $s1, $zero, p_.ret_x
     nop

    # udiv: hi = x % y, lo = x / y
    divu    $s0, $s1
    mfhi    $t0

    # x = y, y = x % y
    move    $s0, $s1
    move    $s1, $t0

    j       p_.loop
     nop

p_.ret_x:
    move    $v0, $s0
    j       p_.restore
     nop

p_.ret_zero:
    move    $v0, $zero

p_.restore:
    lw      $s2, 0($sp)
    lw      $s1, 4($sp)
    lw      $s0, 8($sp)
    lw      $ra, 12($sp)
    addu    $sp, $sp, 16
    jr      $ra
     nop