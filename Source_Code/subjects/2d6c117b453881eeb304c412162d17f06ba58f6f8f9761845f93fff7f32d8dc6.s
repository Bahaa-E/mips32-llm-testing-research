probe:
# ------------------------------------------------------------------
# probe:  sum = SUM_{i=0}^{n-1} (i+1)*a[i]   (mod 2^32)
#   in :  $a0 = read-only word array base, $a1 = length (0..16)
#   out:  $v0 = low 32 bits of the sum
#   uses: lowmul($a0 = item, $a1 = one-based index) -> $v0 = low word
#   keeps: $s0-$s7, $fp, $gp, 8-byte-aligned $sp, caller return path
# ------------------------------------------------------------------
        addiu   $sp, $sp, -32          # 32-byte frame: $sp stays 8-byte aligned
        sw      $ra, 28($sp)           # save caller return path
        sw      $s0,  0($sp)
        sw      $s1,  4($sp)
        sw      $s2,  8($sp)
        sw      $s3, 12($sp)
        sw      $s4, 16($sp)

        move    $s0, $zero             # $s0 = running sum (wraps mod 2^32)
        move    $s1, $a0               # $s1 = array base (read-only)
        move    $s2, $a1               # $s2 = element count
        move    $s3, $zero             # $s3 = i, zero-based
        li      $s4, 1                 # $s4 = i+1, one-based index
        beq     $s2, $zero, p_done     # length 0 -> result 0
        nop

p_loop:
        sll     $t0, $s3, 2            # byte offset = 4*i
        addu    $t1, $s1, $t0          # address of a[i]
        lw      $a0, 0($t1)            # item = a[i] (signed word)
        move    $a1, $s4               # one-based index = i+1
        jal     lowmul                 # $v0 = low 32 bits of item*index
        nop                            # delay slot

        addu    $s0, $s0, $v0          # accumulate, low 32 bits only
        addiu   $s3, $s3, 1            # i++
        addiu   $s4, $s4, 1            # i+1++
        blt     $s3, $s2, p_loop       # more items?
        nop                            # delay slot

p_done:
        move    $v0, $s0               # return low 32 result bits

        lw      $s0,  0($sp)           # restore saved registers
        lw      $s1,  4($sp)
        lw      $s2,  8($sp)
        lw      $s3, 12($sp)
        lw      $s4, 16($sp)
        lw      $ra, 28($sp)           # restore caller return path
        addiu   $sp, $sp, 32           # restore 8-byte-aligned stack
        jr      $ra
        nop                            # delay slot