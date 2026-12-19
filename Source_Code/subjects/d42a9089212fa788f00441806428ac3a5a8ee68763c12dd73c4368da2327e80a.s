probe:
    # Preserve $s0-$s7, $fp, $gp (none used, but stack frame required for alignment)
    addiu $sp, $sp, -40
    sw $s0, 0($sp)
    sw $s1, 4($sp)
    sw $s2, 8($sp)
    sw $s3, 12($sp)
    sw $s4, 16($sp)
    sw $s5, 20($sp)
    sw $s6, 24($sp)
    sw $s7, 28($sp)
    sw $fp, 32($sp)
    sw $gp, 36($sp)

    li $v0, 0            # count = 0
    blez $a1, p_exit    # if length <= 0, return 0
    li $t0, 1           # i = 1
    
p_loop:
    bge $t0, $a1, p_exit
    nop

    # Load current (arr[i]) and previous (arr[i-1])
    sll $t1, $t0, 2     # offset = i * 4
    addu $t2, $a0, $t1  # addr = base + offset
    lw $t3, 0($t2)      # current = arr[i]
    lw $t4, -4($t2)     # previous = arr[i-1]

    # Check if either is zero
    beqz $t3, p_next
    nop
    beqz $t4, p_next
    nop

    # Check signs: XOR the MSBs. If result is negative, signs are opposite.
    xor $t5, $t3, $t4
    bltz $t5, p_inc
    nop
    j p_next
    nop

p_inc:
    addi $v0, $v0, 1

p_next:
    addi $t0, $t0, 1
    j p_loop
    nop

p_exit:
    # Restore registers
    lw $s0, 0($sp)
    lw $s1, 4($sp)
    lw $s2, 8($sp)
    lw $s3, 12($sp)
    lw $s4, 16($sp)
    lw $s5, 20($sp)
    lw $s6, 24($sp)
    lw $s7, 28($sp)
    lw $fp, 32($sp)
    lw $gp, 36($sp)
    addiu $sp, $sp, 40
    jr $ra
    nop