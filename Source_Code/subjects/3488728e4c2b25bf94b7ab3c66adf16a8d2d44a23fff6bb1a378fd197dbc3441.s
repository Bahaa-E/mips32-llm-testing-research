probe:
# ------------------------------------------------------------------
# probe: sum of |element| over a read-only word array, mod 2^32
#   in : $a0 = array base (read-only), $a1 = length (0..16)
#   out: $v0 = low 32 bits of the sum
#   calls helper p_magnitude exactly once per element
# ------------------------------------------------------------------

# ---- prologue: 8-byte aligned frame, save return path + saved regs ----
    addiu   $sp, $sp, -24
    sw      $ra,  20($sp)
    sw      $s0,  16($sp)
    sw      $s1,  12($sp)
    sw      $s2,   8($sp)
    sw      $s3,   4($sp)
    sw      $s4,   0($sp)

    move    $s0, $a0              # $s0 = array base
    move    $s1, $a1              # $s1 = element count
    li      $s2, 0                # $s2 = index i
    li      $s3, 0                # $s3 = running sum (mod 2^32)

p_probe_loop:
    slt     $t0, $s2, $s1         # i < n ?
    beq     $t0, $zero, p_probe_end
    nop

    sll     $t1, $s2, 2           # byte offset = 4*i
    addu    $t1, $s0, $t1
    lw      $s4, 0($t1)           # $s4 = signed element

    move    $a0, $s4              # argument: the item
    jal     p_magnitude           # exactly one magnitude call per item
    nop

    addu    $s3, $s3, $v0         # sum += magnitude (wraps mod 2^32)
    addiu   $s2, $s2, 1
    j       p_probe_loop
    nop

p_probe_end:
    move    $v0, $s3              # low 32 result bits

    lw      $s4,   0($sp)
    lw      $s3,   4($sp)
    lw      $s2,   8($sp)
    lw      $s1,  12($sp)
    lw      $s0,  16($sp)
    lw      $ra,  20($sp)
    addiu   $sp, $sp, 24          # restore 8-byte aligned stack
    jr      $ra                   # caller return path
    nop

# ------------------------------------------------------------------
# p_magnitude: unsigned magnitude of signed value in $a0 -> $v0
#   clobbers nothing but $v0 (caller-saved only)
# ------------------------------------------------------------------
p_magnitude:
    bgez    $a0, p_magnitude_pos
    nop
    subu    $v0, $zero, $a0       # -x ; -2147483648 -> 0x80000000
    jr      $ra
    nop
p_magnitude_pos:
    move    $v0, $a0
    jr      $ra
    nop