probe:
    li      $v0, 0                  # k = 0
    li      $t0, 1                  # t = 2^k = 1
p_probe_loop:
    sltu    $t1, $t0, $a0           # t1 = (t < x) ? 1 : 0   (unsigned)
    beq     $t1, $zero, p_probe_done
    nop
    sll     $t0, $t0, 1             # t = t * 2
    addiu   $v0, $v0, 1             # k = k + 1
    j       p_probe_loop
    nop
p_probe_done:
    jr      $ra                     # return k in $v0; stack untouched (8-byte aligned)
    nop