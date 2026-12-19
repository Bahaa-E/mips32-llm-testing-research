probe:
# ------------------------------------------------------------------
# probe($a0 = const word* base, $a1 = length 0..16) -> $v0
#   $v0 = ( sum of |item| ) mod 2^32
#   one call to the magnitude helper per item, item passed in $a0
# ------------------------------------------------------------------

# ---- prologue ----------------------------------------------------
    subu  $sp, $sp, 16              # 16-byte frame: keeps $sp 8-byte aligned
    sw    $ra, 12($sp)              # caller return path
    sw    $s0,  0($sp)
    sw    $s1,  4($sp)
    sw    $s2,  8($sp)

    move  $s0, $a0                  # $s0 = cursor into the read-only array
    move  $s1, $a1                  # $s1 = items remaining
    move  $s2, $zero                # $s2 = running total (mod 2^32)

    beq   $s1, $zero, p_probe_done  # length 0 -> total 0
    nop

# ---- main loop ---------------------------------------------------
p_probe_loop:
    lw    $a0, 0($s0)               # signed word item -> argument register
    jal   p_magnitude               # exactly one magnitude call per item
    nop                             # filled delay slot
    addu  $s2, $s2, $v0             # unsigned magnitude, wraps mod 2^32
    addiu $s0, $s0, 4               # next word
    addiu $s1, $s1, -1              # one item consumed
    bne   $s1, $zero, p_probe_loop
    nop                             # filled delay slot

p_probe_done:
    move  $v0, $s2                  # low 32 bits of the sum

# ---- epilogue ----------------------------------------------------
    lw    $s2,  8($sp)
    lw    $s1,  4($sp)
    lw    $s0,  0($sp)
    lw    $ra, 12($sp)
    addiu $sp, $sp, 16              # stack restored to caller's 8-byte alignment
    jr    $ra
    nop                             # filled delay slot

# ------------------------------------------------------------------
# p_magnitude: unsigned 32-bit magnitude of the signed word in $a0
#   result in $v0; clobbers only caller-saved $t0 and $v0
#   |x| = (x ^ m) - m  with m = x >> 31 (arithmetic)
#   INT_MIN -> 0x80000000 = 2147483648 unsigned, correct wrap
# ------------------------------------------------------------------
p_magnitude:
    sra   $t0, $a0, 31              # 0x00000000 if x >= 0, 0xFFFFFFFF if x < 0
    xor   $v0, $a0, $t0
    subu  $v0, $v0, $t0
    jr    $ra
    nop                             # filled delay slot