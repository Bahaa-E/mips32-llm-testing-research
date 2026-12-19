probe:
    li   $t2, 0                 # max run length
    beq  $a1, $zero, p_ret      # empty array -> 0
    nop
    lw   $t0, 0($a0)            # current value
    li   $t1, 1                 # current run length
    li   $t3, 1                 # index i
    addiu $t4, $a0, 4           # pointer to element i

p_loop:
    bge  $t3, $a1, p_check      # end of array
    nop
    lw   $t5, 0($t4)
    bne  $t5, $t0, p_diff       # value changed
    nop
    addiu $t1, $t1, 1           # extend current run
    addiu $t3, $t3, 1
    addiu $t4, $t4, 4
    j    p_loop
    nop

p_diff:
    bge  $t1, $t2, p_upd        # finished run is a new maximum
    nop
    j    p_next
    nop
p_upd:
    move $t2, $t1
p_next:
    move $t0, $t5               # begin a new run
    li   $t1, 1
    addiu $t3, $t3, 1
    addiu $t4, $t4, 4
    j    p_loop
    nop

p_check:
    bge  $t1, $t2, p_fin        # trailing run is a new maximum
    nop
    j    p_ret
    nop
p_fin:
    move $t2, $t1
p_ret:
    move $v0, $t2
    jr   $ra
    nop