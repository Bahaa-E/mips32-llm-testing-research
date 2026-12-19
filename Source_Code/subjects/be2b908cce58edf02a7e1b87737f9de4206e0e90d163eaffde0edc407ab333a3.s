probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_count
    nop
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop

p_count:
    addiu   $t0, $zero, 1          # loop counter
    li      $v0, 0                 # rise count
    beq     $a1, $t0, p_done       # length <= 1: no adjacent pairs
    nop
p_loop:
    sll     $t1, $t0, 2
    add     $t2, $a0, $t1
    lw      $t3, -4($t2)           # current element
    lw      $t4, 0($t2)            # next element
    slt     $t5, $t3, $t4          # strict rise?
    add     $v0, $v0, $t5
    addiu   $t0, $t0, 1
    blt     $t0, $a1, p_loop       # more pairs?
    nop
p_done:
    jr      $ra
    nop