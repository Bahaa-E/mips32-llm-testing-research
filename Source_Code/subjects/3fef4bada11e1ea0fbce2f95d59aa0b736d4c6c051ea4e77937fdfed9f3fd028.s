# ------------------------------------------------------------------
# probe : sum (i+1)*a[i]  (mod 2^32), i = 0 .. n-1
#   in : $a0 = base address of read-only word array a[]
#        $a1 = n, element count (0 <= n <= 16)
#   out: $v0 = low 32 bits of the sum
#   calls: lowmul  ($a0 = item, $a1 = one-based index, $v0 = low word)
#   clobbers only caller-saved regs of its own caller; keeps
#   $s0-$s7, $fp, $gp and the 8-byte-aligned stack intact.
# ------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -24         # 24 bytes keeps $sp 8-byte aligned
        sw      $ra,  0($sp)          # save caller return path
        sw      $s0,  4($sp)          # saved-register prologue
        sw      $s1,  8($sp)
        sw      $s2, 12($sp)
        sw      $s3, 16($sp)

        move    $s0, $a0              # $s0 = array base (read-only)
        move    $s1, $a1              # $s1 = n
        li      $s2, 1                # $s2 = one-based index i+1
        li      $s3, 0                # $s3 = running sum (mod 2^32)

        beqz    $s1, p_probe_done     # n == 0 -> result 0
        nop

p_probe_loop:
        sll     $t0, $s2, 2           # byte offset = (i+1)*4
        addu    $t0, $s0, $t0
        lw      $a0, 0($t0)           # $a0 = a[i]  (signed word)
        move    $a1, $s2              # $a1 = i+1
        jal     lowmul                # $v0 = low 32 bits of a[i]*(i+1)
        nop                           # delay slot

        addu    $s3, $s3, $v0         # accumulate low word, wraps mod 2^32
        addiu   $s2, $s2, 1           # next one-based index
        bne     $s2, $s1, p_probe_loop
        nop                           # delay slot

p_probe_done:
        move    $v0, $s3              # return value

        lw      $ra,  0($sp)          # saved-register epilogue
        lw      $s0,  4($sp)
        lw      $s1,  8($sp)
        lw      $s2, 12($sp)
        lw      $s3, 16($sp)
        addiu   $sp, $sp, 24          # stack back to 8-byte-aligned entry value
        jr      $ra
        nop                           # delay slot