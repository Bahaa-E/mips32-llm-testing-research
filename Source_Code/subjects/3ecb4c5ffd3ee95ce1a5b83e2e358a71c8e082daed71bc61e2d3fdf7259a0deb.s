probe:                          # $a0 = 32-bit word; result in $v0 = trailing zero count (32 if word == 0)
                                # Leaf routine: no $s0-$s7, $fp, $gp writes, no stack traffic,
                                # so the 8-byte-aligned $sp and the return path are untouched.
    li    $v0, 32               # default answer for the all-zero word
    beq   $a0, $zero, p_probe_ret
    nop                         # delay-slot filler after branch

    li    $v0, 0                # bit index counter
    li    $t0, 1                # moving single-bit mask (bit i)
    li    $t2, 32               # loop bound

p_probe_loop:
    and   $t1, $a0, $t0         # isolate bit i of the argument
    bne   $t1, $zero, p_probe_ret   # lowest set bit is i -> done
    nop                         # delay-slot filler after branch

    sll   $t0, $t0, 1           # advance mask to bit i+1
    addiu $v0, $v0, 1           # i++
    blt   $v0, $t2, p_probe_loop
    nop                         # delay-slot filler after branch

    li    $v0, 32               # safety: no set bit found within 32 positions

p_probe_ret:
    jr    $ra                   # return to caller
    nop                         # delay-slot filler after jump