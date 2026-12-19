probe:
# ------------------------------------------------------------------
# probe($a0 = const int *a, $a1 = n)  ->  $v0
#   $v0 = sum over i = 0 .. n-1 of (i+1) * a[i]   (low 32 bits)
#   lowmul(item in $a0, one-based index in $a1) -> low word in $v0
#   n is 0..16; a[] elements are signed 32-bit words.
#   Uses only $s0-$s3 (saved/restored) plus caller-saved scratch,
#   so $s0-$s7, $fp, $gp and $ra survive; $sp stays 8-byte aligned.
# ------------------------------------------------------------------
        addiu   $sp, $sp, -24         # 24 bytes: keeps $sp 8-byte aligned
        sw      $ra,  0($sp)          # save caller return path
        sw      $s0,  4($sp)
        sw      $s1,  8($sp)
        sw      $s2, 12($sp)
        sw      $s3, 16($sp)

        move    $s0, $a0              # $s0 = array base (read-only)
        move    $s1, $a1              # $s1 = length n
        li      $s2, 0                # $s2 = i (zero-based)
        li      $s3, 0                # $s3 = running sum (mod 2^32)

p_probe_loop:
        beq     $s2, $s1, p_probe_done # i == n ?  (also covers n == 0)
        nop
        sll     $t0, $s2, 2           # i * 4 (word index -> byte offset)
        addu    $t1, $s0, $t0         # address of a[i]
        lw      $a0, 0($t1)           # argument: item a[i]
        addiu   $a1, $s2, 1           # argument: one-based index i+1
        jal     lowmul                # $v0 = low word of (i+1) * a[i]
        nop                           # delay slot
        addu    $s3, $s3, $v0         # accumulate (wraps mod 2^32)
        addiu   $s2, $s2, 1           # ++i
        j       p_probe_loop          # next item
        nop                           # delay slot

p_probe_done:
        move    $v0, $s3              # return low 32 result bits
        lw      $s3, 16($sp)          # restore saved registers
        lw      $s2, 12($sp)
        lw      $s1,  8($sp)
        lw      $s0,  4($sp)
        lw      $ra,  0($sp)
        addiu   $sp, $sp, 24          # pop frame, $sp 8-byte aligned again
        jr      $ra                   # back to caller
        nop                           # delay slot