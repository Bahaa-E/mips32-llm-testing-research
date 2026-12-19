probe:
    subu    $sp, $sp, 8
    sw      $ra, 4($sp)
    sw      $fp, 0($sp)
    move    $fp, $sp

    # $t0 = abs(x)
    sra     $t1, $a0, 31
    xor     $t0, $a0, $t1
    subu    $t0, $t0, $t1

    # $t2 = 10^9 (largest power of 10 fitting in 32 bits)
    li      $t2, 1000000000

    # $v0 = count, $t3 = abs(x)
    li      $v0, 0
    move    $t3, $t0

    # --- digit 10 (>= 1,000,000,000) ---
    slt     $t4, $t3, $t2
    bne     $t4, $zero, p_d9
    nop
    addiu   $v0, $v0, 1
    div     $t3, $t2
    mflo    $t3
    nop

p_d9:
    # --- digit 9 (>= 100,000,000) ---
    li      $t2, 100000000
    slt     $t4, $t3, $t2
    bne     $t4, $zero, p_d8
    nop
    addiu   $v0, $v0, 1
    div     $t3, $t2
    mflo    $t3
    nop

p_d8:
    # --- digit 8 (>= 10,000,000) ---
    li      $t2, 10000000
    slt     $t4, $t3, $t2
    bne     $t4, $zero, p_d7
    nop
    addiu   $v0, $v0, 1
    div     $t3, $t2
    mflo    $t3
    nop

p_d7:
    # --- digit 7 (>= 1,000,000) ---
    li      $t2, 1000000
    slt     $t4, $t3, $t2
    bne     $t4, $zero, p_d6
    nop
    addiu   $v0, $v0, 1
    div     $t3, $t2
    mflo    $t3
    nop

p_d6:
    # --- digit 6 (>= 100,000) ---
    li      $t2, 100000
    slt     $t4, $t3, $t2
    bne     $t4, $zero, p_d5
    nop
    addiu   $v0, $v0, 1
    div     $t3, $t2
    mflo    $t3
    nop

p_d5:
    # --- digit 5 (>= 10,000) ---
    li      $t2, 10000
    slt     $t4, $t3, $t2
    bne     $t4, $zero, p_d4
    nop
    addiu   $v0, $v0, 1
    div     $t3, $t2
    mflo    $t3
    nop

p_d4:
    # --- digit 4 (>= 1,000) ---
    li      $t2, 1000
    slt     $t4, $t3, $t2
    bne     $t4, $zero, p_d3
    nop
    addiu   $v0, $v0, 1
    div     $t3, $t2
    mflo    $t3
    nop

p_d3:
    # --- digit 3 (>= 100) ---
    li      $t2, 100
    slt     $t4, $t3, $t2
    bne     $t4, $zero, p_d2
    nop
    addiu   $v0, $v0, 1
    div     $t3, $t2
    mflo    $t3
    nop

p_d2:
    # --- digit 2 (>= 10) ---
    li      $t2, 10
    slt     $t4, $t3, $t2
    bne     $t4, $zero, p_d1
    nop
    addiu   $v0, $v0, 1
    div     $t3, $t2
    mflo    $t3
    nop

p_d1:
    # --- digit 1 (always, covers 0 and single-digit values) ---
    addiu   $v0, $v0, 1

    lw      $fp, 0($fp)
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop