probe:                          # $a0 = word-array base (read-only), $a1 = length (0..16)
    addiu   $sp, $sp, -16       # 16 bytes -> $sp stays 8-byte aligned
    sw      $ra, 12($sp)        # save caller return path
    sw      $a0, 4($sp)         # p_cur  = base
    sll     $t0, $a1, 2         # 4 * length
    addu    $t1, $a0, $t0
    sw      $t1, 8($sp)         # p_end  = base + 4*length
    sw      $zero, 0($sp)       # p_sum  = 0 (low 32 bits)

p_loop:                         # cursor != end ?
    lw      $t0, 4($sp)         # p_cur
    lw      $t1, 8($sp)         # p_end
    beq     $t0, $t1, p_done
    nop                         # branch delay slot
    lw      $a0, 0($t0)         # item = *p_cur
    addiu   $t0, $t0, 4         # advance cursor before the call
    sw      $t0, 4($sp)
    jal     positive            # $v0 = max(0, item), exactly one call per item
    nop                         # jump delay slot
    lw      $t2, 0($sp)         # p_sum
    addu    $t2, $t2, $v0       # wrap-around (mod 2^32) accumulation
    sw      $t2, 0($sp)
    j       p_loop
    nop                         # jump delay slot

p_done:
    lw      $v0, 0($sp)         # return low 32 result bits
    lw      $ra, 12($sp)        # restore return path
    addiu   $sp, $sp, 16        # restore 8-byte-aligned stack
    jr      $ra
    nop                         # jump delay slot
    # $s0-$s7, $fp, $gp are never written; only caller-saved regs and the
    # saved frame above are used.