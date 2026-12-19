probe:
# ---------------------------------------------------------------------
# probe($a0 = base of read-only word array, $a1 = length 0..16)
#   -> $v0 = (sum of max(0, item) over all items) mod 2^32
#
# Strategy: keep ALL loop state in a private stack frame, because the
# helper `positive` is free to destroy every caller-saved register
# ($a0-$a3, $v0-$v1, $t0-$t9).  No $s0-$s7, no $fp and no $gp is ever
# written, so those are preserved automatically.  $ra is saved and the
# frame is 24 bytes (a multiple of 8), so $sp stays 8-byte aligned
# throughout and is restored exactly on exit.
#
# Frame layout (offsets from $sp):
#    0 : saved $ra          (caller return path)
#    4 : p_base             (array base, read-only)
#    8 : p_len              (element count)
#   12 : p_sum              (running total, wraps mod 2^32)
#   16 : p_i                (loop index)
# ---------------------------------------------------------------------

        addiu   $sp, $sp, -24         # 24-byte frame keeps $sp 8-aligned
        sw      $ra,   0($sp)         # save return path
        sw      $a0,   4($sp)         # p_base
        sw      $a1,   8($sp)         # p_len
        sw      $zero, 12($sp)        # p_sum = 0
        sw      $zero, 16($sp)        # p_i   = 0
        nop

p_loop:
        lw      $t0, 16($sp)          # i
        lw      $t1,  8($sp)          # len
        slt     $t2, $t0, $t1         # i < len ?
        beq     $t2, $zero, p_done    # no -> finished (len==0 exits at once)
        nop

        lw      $t3,  4($sp)          # base
        sll     $t4, $t0, 2           # i * 4 (word index -> byte offset)
        addu    $t3, $t3, $t4
        lw      $a0,  0($t3)          # item (signed word, read-only load)

        jal     positive              # $v0 = max(0, item); clobbers $t*
        nop

        lw      $t5, 12($sp)          # reload: $t5 was destroyed by helper
        addu    $t5, $t5, $v0         # p_sum += max(0,item)  (mod 2^32)
        sw      $t5, 12($sp)

        addiu   $t6, $t0, 1           # i++
        sw      $t6, 16($sp)

        j       p_loop
        nop

p_done:
        lw      $v0, 12($sp)          # low 32 bits of the sum
        lw      $ra,  0($sp)          # restore caller return path
        addiu   $sp, $sp, 24          # restore 8-byte-aligned stack
        jr      $ra
        nop