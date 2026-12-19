probe:
# probe: $a0 = base address of word array, $a1 = length (0..16)
# Returns in $v0 the maximum sum over all contiguous subarrays,
# where the empty subarray is allowed (so the result is >= 0).
# Kadane scan: cur = max(0, cur + a[i]);  best = max(best, cur).
    addiu $sp, $sp, -24          # 8-byte aligned frame (24 is a multiple of 8)
    sw    $ra, 20($sp)
    sw    $s0, 16($sp)
    sw    $s1, 12($sp)
    sw    $s2,  8($sp)
    sw    $s3,  4($sp)
    sw    $s4,  0($sp)

    move  $s0, $a0               # $s0 = base
    move  $s1, $a1               # $s1 = n
    move  $s2, $zero             # $s2 = i = 0
    li    $s3, 0                 # $s3 = cur = 0
    li    $s4, 0                 # $s4 = best = 0 (empty subarray)
    beq   $s1, $zero, p_done     # n == 0 -> answer 0
    nop

p_loop:
    sll   $t0, $s2, 2            # byte offset = 4*i
    add   $t0, $s0, $t0
    lw    $t1, 0($t0)            # $t1 = a[i]
    add   $s3, $s3, $t1          # cur = cur + a[i]
    bgez  $s3, p_nonneg          # cur < 0 ?
    nop
    move  $s3, $zero             # cur < 0: discard the prefix, cur = 0
    j     p_next
    nop

p_nonneg:
    slt   $t2, $s4, $s3          # best < cur ?
    beq   $t2, $zero, p_next
    nop
    move  $s4, $s3               # best = cur

p_next:
    addiu $s2, $s2, 1            # ++i
    bne   $s2, $s1, p_loop
    nop

p_done:
    move  $v0, $s4               # low 32 bits of the maximum sum
    lw    $ra, 20($sp)
    lw    $s0, 16($sp)
    lw    $s1, 12($sp)
    lw    $s2,  8($sp)
    lw    $s3,  4($sp)
    lw    $s4,  0($sp)
    addiu $sp, $sp, 24           # stack restored, 8-byte aligned
    jr    $ra
    nop