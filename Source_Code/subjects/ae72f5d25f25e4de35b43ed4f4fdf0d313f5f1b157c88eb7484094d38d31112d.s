probe:
        addiu   $sp, $sp, -24         # keep $sp 8-byte aligned
        sw      $ra, 20($sp)
        sw      $s0, 16($sp)
        sw      $s1, 12($sp)
        sw      $s2, 8($sp)
        sw      $s3, 4($sp)

        move    $s0, $a0              # x
        bgez    $s0, p_have_mag
        nop
        subu    $s0, $zero, $s0       # magnitude of x (unsigned view)
p_have_mag:
        li      $s1, 0                # running alternating sum
        li      $s2, 1                # +1 on units digit, then alternates
        li      $t0, 10               # decimal base

p_loop:
        beq     $s0, $zero, p_done    # no digits left
        nop
        divu    $s0, $t0              # hi = next digit, lo = remaining value
        mfhi    $s3                   # current decimal digit
        mflo    $s0                   # strip that digit
        bgez    $s2, p_add
        nop
        subu    $s1, $s1, $s3         # odd position: subtract
        j       p_sign
        nop
p_add:
        addu    $s1, $s1, $s3         # even position: add
p_sign:
        subu    $s2, $zero, $s2       # flip sign for next digit
        j       p_loop
        nop

p_done:
        move    $v0, $s1              # low 32 bits of the result
        lw      $s3, 4($sp)
        lw      $s2, 8($sp)
        lw      $s1, 12($sp)
        lw      $s0, 16($sp)
        lw      $ra, 20($sp)
        addiu   $sp, $sp, 24          # restore 8-byte-aligned stack
        jr      $ra
        nop