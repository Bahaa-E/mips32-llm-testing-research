# ------------------------------------------------------------------
# probe: sum of |element| over a read-only word array, modulo 2^32
#   in : $a0 = base address of word array (read-only), $a1 = length (0..16)
#   out: $v0 = low 32 bits of the sum of magnitudes
#   calls the magnitude helper exactly once per element
#   preserves $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned stack
# ------------------------------------------------------------------
probe:
    subu  $sp, $sp, 24              # 24 bytes -> $sp stays 8-byte aligned
    sw    $ra,  0($sp)
    sw    $s0,  4($sp)
    sw    $s1,  8($sp)
    sw    $s2, 12($sp)
    sw    $s3, 16($sp)

    move  $s0, $a0                  # $s0 = array cursor (base)
    move  $s1, $a1                  # $s1 = element count
    move  $s2, $zero                # $s2 = running sum (mod 2^32)
    move  $s3, $zero                # $s3 = index

    beq   $s1, $zero, p_probe_done  # length 0 -> no magnitude calls
    nop

p_probe_loop:
    lw    $t0, 0($s0)               # signed element
    move  $a0, $t0                  # magnitude argument in $a0
    jal   p_magnitude               # one call per item, result in $v0
    nop
    addu  $s2, $s2, $v0             # unsigned accumulate, wraps mod 2^32
    addiu $s0, $s0, 4               # next word
    addiu $s3, $s3, 1
    bne   $s3, $s1, p_probe_loop
    nop

p_probe_done:
    move  $v0, $s2                  # low 32 result bits

    lw    $s3, 16($sp)
    lw    $s2, 12($sp)
    lw    $s1,  8($sp)
    lw    $s0,  4($sp)
    lw    $ra,  0($sp)
    addiu $sp, $sp, 24              # restore caller's 8-byte-aligned stack
    jr    $ra                       # caller return path
    nop

# ------------------------------------------------------------------
# p_magnitude: $a0 = signed value  ->  $v0 = unsigned magnitude
#   -2147483648 maps to 0x80000000 via two's-complement negation
#   clobbers nothing but $v0 (caller-saved only)
# ------------------------------------------------------------------
p_magnitude:
    bgez  $a0, p_mag_nonneg
    nop
    subu  $v0, $zero, $a0           # negative: negate (unsigned result)
    jr    $ra
    nop
p_mag_nonneg:
    move  $v0, $a0                  # zero or positive: identity
    jr    $ra
    nop