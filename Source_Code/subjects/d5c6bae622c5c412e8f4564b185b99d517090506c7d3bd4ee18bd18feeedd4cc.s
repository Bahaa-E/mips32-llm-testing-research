probe:
# ------------------------------------------------------------------
# probe : number of decimal digits of abs(x), x = $a0 (32-bit word)
#         abs(0) counts as one digit.
#         Result (low 32 bits) returned in $v0.
#         Preserves $s0-$s7, $fp, $gp; stack stays 8-byte aligned.
# ------------------------------------------------------------------
        addiu   $sp, $sp, -16          # 8-byte aligned frame
        sw      $ra, 12($sp)           # keep caller return path
        sw      $s0, 8($sp)            # preserve $s0

        move    $s0, $a0               # s0 = x

        beq     $s0, $zero, p_zero     # x == 0  ->  exactly one digit
        nop

        bgez    $s0, p_magnitude       # x >= 0  ->  magnitude is x
        nop

        sub     $s0, $zero, $s0        # x < 0   ->  two's complement negate
                                       # (0x80000000 stays 0x80000000 and is
                                       #  read as unsigned 2^31 = 2147483648)

p_magnitude:
        # $s0 = |x| treated as an unsigned 32-bit value in [1, 2^31]
        # Unrolled threshold ladder: all powers used fit in 32 bits.
        li      $v0, 1
        li      $t0, 10
        bltu    $s0, $t0, p_done       # |x| < 10          -> 1 digit
        nop
        addiu   $v0, $v0, 1
        li      $t0, 100
        bltu    $s0, $t0, p_done       # |x| < 100         -> 2 digits
        nop
        addiu   $v0, $v0, 1
        li      $t0, 1000
        bltu    $s0, $t0, p_done       # |x| < 1000        -> 3 digits
        nop
        addiu   $v0, $v0, 1
        li      $t0, 10000
        bltu    $s0, $t0, p_done       # |x| < 10^4        -> 4 digits
        nop
        addiu   $v0, $v0, 1
        li      $t0, 100000
        bltu    $s0, $t0, p_done       # |x| < 10^5        -> 5 digits
        nop
        addiu   $v0, $v0, 1
        li      $t0, 1000000
        bltu    $s0, $t0, p_done       # |x| < 10^6        -> 6 digits
        nop
        addiu   $v0, $v0, 1
        li      $t0, 10000000
        bltu    $s0, $t0, p_done       # |x| < 10^7        -> 7 digits
        nop
        addiu   $v0, $v0, 1
        li      $t0, 100000000
        bltu    $s0, $t0, p_done       # |x| < 10^8        -> 8 digits
        nop
        addiu   $v0, $v0, 1
        li      $t0, 1000000000
        bltu    $s0, $t0, p_done       # |x| < 10^9        -> 9 digits
        nop
        addiu   $v0, $v0, 1            # |x| >= 10^9       -> 10 digits

p_done:
        lw      $s0, 8($sp)            # restore saved register
        lw      $ra, 12($sp)           # restore caller return path
        addiu   $sp, $sp, 16           # stack back to 8-byte alignment
        jr      $ra
        nop

p_zero:
        li      $v0, 1                 # zero has one digit
        j       p_done
        nop