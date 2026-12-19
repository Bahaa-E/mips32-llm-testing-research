probe:
    # --- compute abs(x) in $a0 ---
    bltz $a0, p_neg_x
    nop
p_have_x:
    # --- compute abs(y) in $a1 ---
    bltz $a1, p_neg_y
    nop
p_have_y:
    # gcd(0,0) = 0 handled naturally: if y == 0, result is x
    beq  $a1, $zero, p_done
    nop
p_loop:
    # unsigned Euclidean step: (x, y) -> (y, x mod y)
    div  $a0, $a1
    mfhi $t0              # remainder in $t0
    move $a0, $a1
    move $a1, $t0
    bne  $a1, $zero, p_loop
    nop
p_done:
    move $v0, $a0         # return low 32 bits (unsigned gcd)
    jr   $ra
    nop

p_neg_x:
    sub  $a0, $zero, $a0  # $a0 = -x (two's complement; 0x80000000 maps to itself)
    j    p_have_x
    nop

p_neg_y:
    sub  $a1, $zero, $a1  # $a1 = -y
    j    p_have_y
    nop