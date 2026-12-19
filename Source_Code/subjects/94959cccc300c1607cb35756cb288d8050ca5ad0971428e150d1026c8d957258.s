probe:
    # Preserve $s0-$s7 on stack
    subu    $sp, $sp, 36        # 9 words (8 for s0-s7, 1 for alignment)
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)

    li      $v0, 0              # Count = 0
    blez    $a1, p_done         # If length <= 0, return 0
    nop

    # Use $s0 as outer index (i), $s1 as inner index (j)
    li      $s0, 0              # i = 0
p_outer:
    lw      $t0, 0($a0)         # current = array[i]
    
    # Check if current is unique by scanning array[0...i-1]
    li      $s1, 0              # j = 0
p_inner:
    beq     $s1, $s0, p_unique  # Reached i, element is unique
    nop
    
    sll     $t2, $s1, 2         # j * 4
    addu    $t2, $t2, $a0       # base + offset
    lw      $t3, 0($t2)         # array[j]
    beq     $t0, $t3, p_next    # Found duplicate, skip
    nop
    
    addiu   $s1, $s1, 1         # j++
    j       p_inner
    nop

p_unique:
    addiu   $v0, $v0, 1         # count++

p_next:
    addiu   $a0, $a0, 4         # move base pointer
    addiu   $s0, $s0, 1         # i++
    blt     $s0, $a1, p_outer   # if i < length, continue
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    addu    $sp, $sp, 36
    jr      $ra
    nop