probe:
    # --- abs(a0) -> $t0  (branchless two's-complement absolute value) ---
    sra  $t1, $a0, 31          # $t1 = 0x00000000 if a0 >= 0, else 0xFFFFFFFF
    xor  $t0, $a0, $t1         # flip all bits when negative
    sub  $t0, $t0, $t1         # add 1 when negative  => |a0|

    # --- abs(a1) -> $t2 ---
    sra  $t3, $a1, 31
    xor  $t2, $a1, $t3
    sub  $t2, $t2, $t3         # => |a1|

    # --- Euclidean algorithm on unsigned ($t0, $t2) ---
    # Invariant: gcd(a,b) == gcd(b, a mod b); stop when b == 0.
    # gcd(0,0) falls through immediately and returns a == 0.
p_loop:
    beq  $t2, $zero, p_done    # b == 0 ?  gcd is a
    nop
    move $t4, $t2              # t = b
    divu $t0, $t2              # unsigned a / b  (quotient -> LO, remainder -> HI)
    mfhi $t2                   # b = a mod b
    move $t0, $t4              # a = t
    j    p_loop
    nop

p_done:
    move $v0, $t0              # low 32 result bits
    jr   $ra                   # return to caller
    nop