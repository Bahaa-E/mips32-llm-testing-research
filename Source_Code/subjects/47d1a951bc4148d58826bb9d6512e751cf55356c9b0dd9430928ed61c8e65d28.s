# ---------------------------------------------------------------
# probe: reverse all 32 bits of the 32-bit word in $a0
#   in :  $a0  = source word
#   out:  $v0  = bit-reversed word (low 32 bits)
#   uses only caller-saved temporaries ($t0-$t3, $v0), so
#   $s0-$s7, $fp, $gp and $ra are untouched and $sp is never
#   modified (it stays 8-byte aligned, no frame is created).
# ---------------------------------------------------------------
probe:
    li      $v0, 0                  # result accumulator = 0
    li      $t0, 32                 # bit counter = 32
    move    $t1, $a0                # private working copy of source

p_probe_loop:
    beq     $t0, $zero, p_probe_done
    nop                             # delay-slot nop after branch

    andi    $t2, $t1, 1             # t2 = current lowest bit of source
    sll     $v0, $v0, 1             # open a slot at the low end of result
    or      $v0, $v0, $t2           # push that bit into the result
    srl     $t1, $t1, 1             # logical right shift of source
    sll     $t3, $t2, 31            # place the extracted bit at bit 31
    or      $t1, $t1, $t3           # rotate source right by one
    addi    $t0, $t0, -1            # one more bit consumed

    j       p_probe_loop
    nop                             # delay-slot nop after jump

p_probe_done:
    jr      $ra                     # return to caller
    nop                             # delay-slot nop on the return path