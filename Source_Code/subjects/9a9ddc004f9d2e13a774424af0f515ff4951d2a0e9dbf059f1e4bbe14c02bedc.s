probe:
# ------------------------------------------------------------------
# probe :  sum = SUM_{i=0}^{n-1} ( (i+1) * a[i] )   (mod 2^32)
#   in :  $a0 = base address of read-only word array a[]
#         $a1 = n  (0 <= n <= 16)
#   out:  $v0 = low 32 bits of the sum
#   each item is multiplied by calling the supplied helper lowmul
#         $a0 = a[i] , $a1 = i+1  ->  $v0 = low 32 bits of product
#   preserves $s0-$s7, $fp, $gp, $ra and the 8-byte aligned $sp
# ------------------------------------------------------------------

    addiu   $sp, $sp, -24         # 24 bytes: keeps $sp 8-byte aligned
    sw      $ra,  0($sp)
    sw      $s0,  4($sp)
    sw      $s1,  8($sp)
    sw      $s2, 12($sp)
    sw      $s3, 16($sp)
    sw      $s4, 20($sp)

    move    $s0, $a0              # $s0 = array base (never modified)
    move    $s1, $a1              # $s1 = element count n
    li      $s2, 0                # $s2 = i        (zero-based)
    li      $s3, 1                # $s3 = i + 1    (one-based)
    li      $s4, 0                # $s4 = running sum (wraps mod 2^32)
    b       p_test                # go to loop condition first (n may be 0)
    nop

p_loop:
    sll     $t0, $s2, 2           # $t0 = 4*i  (byte offset)
    add     $t1, $s0, $t0         # $t1 = &a[i]
    lw      $t2, 0($t1)           # $t2 = a[i]  (signed word)

    move    $a0, $t2              # helper arg 1 : the item
    move    $a1, $s3              # helper arg 2 : one-based index
    jal     lowmul                # $v0 = low 32 bits of (i+1)*a[i]
    nop                           # delay slot

    add     $s4, $s4, $v0         # accumulate (32-bit wrap = mod 2^32)
    addi    $s2, $s2, 1           # ++i
    addi    $s3, $s3, 1           # ++(i+1)

p_test:
    slt     $t0, $s2, $s1         # $t0 = 1 while i < n  (n >= 0 here)
    bne     $t0, $zero, p_loop    # next item
    nop

    move    $v0, $s4              # return the low 32 result bits

p_exit:
    lw      $ra,  0($sp)          # restore caller state
    lw      $s0,  4($sp)
    lw      $s1,  8($sp)
    lw      $s2, 12($sp)
    lw      $s3, 16($sp)
    lw      $s4, 20($sp)
    addiu   $sp, $sp, 24          # restore 8-byte aligned stack pointer
    jr      $ra                   # back to caller
    nop