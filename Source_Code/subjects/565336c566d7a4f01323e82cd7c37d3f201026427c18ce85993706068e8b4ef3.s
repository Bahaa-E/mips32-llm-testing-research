# ------------------------------------------------------------------
# probe: sum (i+1)*a[i] mod 2^32, i = 0 .. n-1
#   in : $a0 = base address of read-only word array
#        $a1 = length (0 .. 16)
#   out: $v0 = low 32 bits of the sum
#   each element is multiplied by its one-based index through the
#   supplied helper lowmul (item in $a0, index in $a1, low word in $v0)
#   preserves $s0-$s7, $fp, $gp, $ra and the 8-byte aligned $sp
# ------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -24            # frame: 5 saved regs + $ra (8-byte aligned)
        sw      $s0,  0($sp)
        sw      $s1,  4($sp)
        sw      $s2,  8($sp)
        sw      $s3, 12($sp)
        sw      $s4, 16($sp)
        sw      $ra, 20($sp)

        move    $s0, $a0                 # $s0 = array base (kept across calls)
        move    $s1, $a1                 # $s1 = length
        move    $s2, $zero               # $s2 = running sum (wraps mod 2^32)
        move    $s3, $zero               # $s3 = zero-based index i

        beq     $s1, $zero, p_done       # length 0 -> result 0
        nop

p_loop:
        sll     $s4, $s3, 2              # byte offset = i*4
        addu    $s4, $s0, $s4            # $s4 = &a[i]
        lw      $a0, 0($s4)              # $a0 = a[i]  (item)
        addiu   $a1, $s3, 1              # $a1 = i+1   (one-based index)

        jal     lowmul                   # $v0 = low word of (i+1)*a[i]
        nop

        addu    $s2, $s2, $v0            # accumulate low 32 bits
        addiu   $s3, $s3, 1              # ++i
        bne     $s3, $s1, p_loop         # while i != length
        nop

p_done:
        move    $v0, $s2                 # return low 32 result bits

        lw      $s0,  0($sp)
        lw      $s1,  4($sp)
        lw      $s2,  8($sp)
        lw      $s3, 12($sp)
        lw      $s4, 16($sp)
        lw      $ra, 20($sp)
        addiu   $sp, $sp, 24             # restore 8-byte aligned stack
        jr      $ra                      # caller return path
        nop