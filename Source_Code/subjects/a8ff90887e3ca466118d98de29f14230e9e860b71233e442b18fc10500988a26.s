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
    addiu   $t0, $zero, 1          # $t0 = 1 (index)
    li      $v0, 0                 # $v0 = 0 (count)
    beq     $a1, $t0, p_ret       # if length <= 1, no pairs
    nop
    beq     $a1, $zero, p_ret     # if length == 0, return 0
    nop
    sll     $t1, $a1, 2           # $t1 = length * 4 (byte offset)
    addu    $t1, $a0, $t1         # $t1 = end address
    addiu   $a0, $a0, 4           # $a0 = &arr[1]
    nop

p_loop:
    lw      $t2, 0($a0)           # $t2 = arr[i]
    lw      $t3, -4($a0)          # $t3 = arr[i-1]
    slt     $t4, $t3, $t2         # $t4 = (arr[i-1] < arr[i])
    addu    $v0, $v0, $t4         # count += strict rise?
    addiu   $a0, $a0, 4           # advance pointer
    nop
    bne     $a0, $t1, p_loop      # loop while pointer != end
    nop

p_ret:
    jr      $ra
    nop