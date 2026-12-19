# ---------------------------------------------------------------
# probe: return 1 in $v0 if the signed word array is nondecreasing,
#        0 otherwise.
#   $a0 = base address of read-only word array
#   $a1 = length (0..16)
# Clobbers only caller-saved $t0-$t4 and $v0; $s0-$s7, $fp, $gp,
# $sp and $ra are preserved.
# ---------------------------------------------------------------
probe:
        addiu   $sp, $sp, -8              # 8-byte-aligned frame
        sw      $ra, 0($sp)               # save caller return path

        li      $v0, 1                    # assume nondecreasing
        blez    $a1, p_probe_ret          # length 0 -> trivially true
        nop

        move    $t0, $a0                  # $t0 -> current element
        lw      $t1, 0($t0)               # $t1 = previous element
        addiu   $t2, $a1, -1              # $t2 = n-1 comparisons left

p_probe_loop:
        addiu   $t0, $t0, 4               # advance one word
        lw      $t3, 0($t0)               # $t3 = current element
        slt     $t4, $t3, $t1             # $t4 = 1 if current < previous
        bne     $t4, $zero, p_probe_false # order violated
        nop
        move    $t1, $t3                  # previous = current
        addiu   $t2, $t2, -1              # one comparison fewer
        bnez    $t2, p_probe_loop         # keep scanning
        nop

        b       p_probe_ret               # all pairs ordered
        nop

p_probe_false:
        li      $v0, 0                    # strictly decreasing pair found

p_probe_ret:
        lw      $ra, 0($sp)               # restore caller return path
        addiu   $sp, $sp, 8               # restore 8-byte-aligned stack
        jr      $ra
        nop