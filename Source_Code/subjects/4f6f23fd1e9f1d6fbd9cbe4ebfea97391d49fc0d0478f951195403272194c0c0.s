probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_body
    nop
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop

p_body:
    addiu   $t0, $zero, 1          # t0 = 1 (loop counter)
    addiu   $t1, $zero, 0          # t1 = 0 (count)
    addiu   $t2, $zero, 0          # t2 = 0 (prev sign: 0=zero, 1=pos, 2=neg)
    beq     $a1, $zero, p_ret      # if length == 0, return 0
    nop
    lw      $t3, 0($a0)            # load first element
    sra     $t4, $t3, 31           # t4 = 1 if negative, else 0
    slt     $t5, $zero, $t3        # t5 = 1 if positive
    add     $t2, $t4, $t5          # t2 = sign code (0, 1, or 2)
    addiu   $a0, $a0, 4            # advance pointer
    j       p_test
    nop

p_loop:
    lw      $t3, 0($a0)            # load next element
    sra     $t4, $t3, 31           # t4 = 1 if negative, else 0
    slt     $t5, $zero, $t3        # t5 = 1 if positive
    add     $t6, $t4, $t5          # t6 = current sign code
    # Check if prev and cur are strictly opposite signs
    # (prev=1,cur=2) or (prev=2,cur=1)
    xori    $t7, $t2, 3            # t7 = 3 - prev
    beq     $t6, $t7, p_incr       # if cur == 3-prev, signs are opposite
    nop
    j       p_no_incr
    nop

p_incr:
    addiu   $t1, $t1, 1            # count++

p_no_incr:
    mov     $t2, $t6               # prev = cur
    addiu   $a0, $a0, 4            # advance pointer
    addiu   $t0, $t0, 1            # i++

p_test:
    slt     $t8, $t0, $a1          # t8 = (i < length)
    bne     $t8, $zero, p_loop     # if i < length, continue
    nop

p_ret:
    mov     $v0, $t1               # return count
    jr      $ra
    nop