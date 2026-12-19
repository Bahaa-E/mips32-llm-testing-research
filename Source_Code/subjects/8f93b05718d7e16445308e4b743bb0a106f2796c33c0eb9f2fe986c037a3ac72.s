probe:
    # t0 = |a0| (branchless signed abs; 0x80000000 maps to 2^31 unsigned)
    sra  $t2, $a0, 31
    xor  $t0, $a0, $t2
    sub  $t0, $t0, $t2
    # t1 = |a1|
    sra  $t2, $a1, 31
    xor  $t1, $a1, $t2
    sub  $t1, $t1, $t2
p_loop:
    beq  $t1, $zero, p_done   # b == 0 -> result is a (handles gcd(0,0)=0)
    nop
    divu $t0, $t1             # HI = a mod b (unsigned, safe for 2^31)
    mfhi $t2
    move $t0, $t1             # a <- b
    move $t1, $t2             # b <- a mod b
    j    p_loop
    nop
p_done:
    move $v0, $t0             # low 32 bits of gcd
    jr   $ra                  # $s0-$s7/$fp/$gp/$sp/$ra untouched
    nop