# probe: Maximum subarray sum (empty allowed, result >= 0)
# $a0 = base address of word array, $a1 = length (0..16)
# Returns low 32 bits of result in $v0
# Preserves $s0-$s7, $fp, $gp; 8-byte-aligned stack restored

probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)

    # s0 = array base, s1 = length, s2 = i, s3 = running sum, s4 = best
    move    $s0, $a0
    move    $s1, $a1
    li      $s4, 0              # best = 0 (empty subarray)
    li      $s3, 0              # running sum = 0
    li      $s2, 0              # i = 0
    b       p_loop_test
    nop

p_loop:
    sll     $t0, $s2, 2
    add     $t0, $t0, $s0
    lw      $t1, 0($t0)         # t1 = array[i]
    add     $s3, $s3, $t1       # running_sum += array[i]
    slt     $t2, $s3, $zero     # t2 = (running_sum < 0)
    beq     $t2, $zero, p_no_reset
    nop
    move    $s3, $zero          # running_sum = 0
    b       p_no_reset
    nop
p_no_reset:
    slt     $t2, $s4, $s3       # t2 = (best < running_sum)
    beq     $t2, $zero, p_advance
    nop
    move    $s4, $s3            # best = running_sum
    b       p_advance
    nop
p_advance:
    addiu   $s2, $s2, 1         # i++
p_loop_test:
    slt     $t2, $s2, $s1       # t2 = (i < length)
    bne     $t2, $zero, p_loop
    nop

    move    $v0, $s4            # return best

    lw      $ra, 20($sp)
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop