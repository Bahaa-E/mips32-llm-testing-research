probe:
# ------------------------------------------------------------------
# probe: saturating signed 32-bit addition
#   in :  $a0 = x , $a1 = y   (32-bit words, two's complement)
#   out:  $v0 = low 32 bits of clamp(x + y)
#           x + y >  2^31 - 1  ->  0x7FFFFFFF
#           x + y < -2^31      ->  0x80000000
#           otherwise          ->  exact sum
#   Leaf routine: no stack frame is created, so the 8-byte-aligned
#   stack pointer is left exactly as received; $ra is never modified,
#   so the caller return path is intact; $s0-$s7, $fp, $gp untouched.
#   Only caller-saved $t0-$t2 and the return value $v0 are used.
# ------------------------------------------------------------------

    addu  $t0, $a0, $a1          # t0 = (x + y) mod 2^32  (wrap-around sum)
    xor   $t1, $a0, $a1          # bit31(t1) = sign(x) XOR sign(y)
    bgez  $t1, p_exact           # operands of opposite sign: overflow impossible
    nop                          # explicit delay-slot filler

    xor   $t2, $t0, $a0          # bit31(t2) = sign(sum) XOR sign(x)
    bgez  $t2, p_overflow        # same operand signs but flipped result sign
    nop                          # explicit delay-slot filler

p_exact:
    move  $v0, $t0               # exact result, no saturation needed
    jr    $ra                    # return to caller
    nop                          # explicit delay-slot filler

p_overflow:
    bgez  $a0, p_pos_sat         # x >= 0  ->  positive overflow
    nop                          # explicit delay-slot filler

    li    $v0, 0x80000000        # negative saturation: -2^31
    jr    $ra                    # return to caller
    nop                          # explicit delay-slot filler

p_pos_sat:
    li    $v0, 0x7FFFFFFF        # positive saturation: 2^31 - 1
    jr    $ra                    # return to caller
    nop                          # explicit delay-slot filler