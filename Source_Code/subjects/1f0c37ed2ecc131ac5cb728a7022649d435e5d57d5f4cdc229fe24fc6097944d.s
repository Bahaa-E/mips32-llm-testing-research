probe:
# ------------------------------------------------------------------
# probe: sum of |item| over the word array, modulo 2^32
#   in : $a0 = read-only word-array base, $a1 = length (0..16)
#   out: $v0 = low 32 bits of the sum
#   keeps: $s0-$s7, $fp, $gp, $ra, 8-byte-aligned $sp
# ------------------------------------------------------------------
        addiu   $sp, $sp, -16         # 16-byte frame -> $sp stays 8-byte aligned
        sw      $ra,  0($sp)          # caller return path
        sw      $s0,  4($sp)          # running total (mod 2^32)
        sw      $s1,  8($sp)          # read cursor
        sw      $s2, 12($sp)          # items remaining

        li      $s0, 0                # total = 0
        move    $s1, $a0              # cursor = base
        move    $s2, $a1              # counter = length

p_probe_loop:
        beqz    $s2, p_probe_done     # length 0 (or drained) -> done
        nop

        lw      $a0, 0($s1)           # fetch signed item (read-only access)
        addiu   $s1, $s1, 4           # advance one word
        addiu   $s2, $s2, -1          # one item consumed

        jal     p_probe_mag           # exactly one magnitude call per item
        nop                           # delay slot

        addu    $s0, $s0, $v0         # total += |item|, wraps mod 2^32
        j       p_probe_loop          # next item
        nop

p_probe_done:
        move    $v0, $s0              # low 32 result bits

        lw      $ra,  0($sp)          # restore caller state
        lw      $s0,  4($sp)
        lw      $s1,  8($sp)
        lw      $s2, 12($sp)
        addiu   $sp, $sp, 16          # restore 8-byte-aligned stack
        jr      $ra                   # back to caller
        nop

# ------------------------------------------------------------------
# p_probe_mag: unsigned magnitude of the signed value in $a0 -> $v0
#   clobbers only $t0 (caller-saved) and $v0 (its own result)
#   -2147483648 maps to 0x80000000, i.e. its magnitude mod 2^32
# ------------------------------------------------------------------
p_probe_mag:
        sra     $t0, $a0, 31          # $t0 = -1 if negative, else 0
        xor     $v0, $a0, $t0         # conditional bitwise complement
        subu    $v0, $v0, $t0         # conditional increment (two's complement)
        jr      $ra                   # return magnitude
        nop