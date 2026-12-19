probe:
    li      $t0, 0               # $t0 = reversed result accumulator
    li      $t1, 32              # $t1 = bit counter
    li      $t2, 1               # $t2 = constant 1
p_loop:
    andi    $t3, $a0, 1          # $t3 = lowest bit of input word
    beq     $t3, $zero, p_shift  # skip set if bit is 0
    nop
    ori     $t0, $t0, 1          # set lowest bit of result
p_shift:
    sll     $t0, $t0, 1          # make room for next (higher) input bit
    srl     $a0, $a0, 1          # advance input toward its lowest bit
    addi    $t1, $t1, -1         # decrement counter
    bne     $t1, $zero, p_loop   # repeat while bits remain
    nop
    move    $v0, $t0             # return low 32 result bits
    jr      $ra                  # caller-saved regs only used; $s0-$s7, $fp, $gp untouched; stack never modified, so 8-byte alignment and return path intact
    nop