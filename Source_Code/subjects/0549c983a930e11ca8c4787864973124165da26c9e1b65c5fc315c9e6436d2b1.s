# ------------------------------------------------------------------
# probe : sum of |element| over a read-only word array, mod 2^32
#
#   in :  $a0 = base address of word array (read-only, 0..16 items)
#         $a1 = number of items (0..16)
#   out :  $v0 = low 32 bits of the sum of magnitudes
#
#   preserves : $s0-$s7, $fp, $gp, $ra, 8-byte-aligned $sp
#   clobbers  : caller-saved registers only (plus $v0 result)
# ------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -24              # 8-byte-aligned frame
        sw      $ra,  20($sp)
        sw      $s0,  16($sp)
        sw      $s1,  12($sp)
        sw      $s2,   8($sp)
        sw      $s3,   4($sp)

        move    $s0, $a0                   # array base
        move    $s1, $a1                   # length
        move    $s2, $zero                 # running sum (mod 2^32)
        move    $s3, $zero                 # index i

p_probe_loop:
        sltu    $t0, $s3, $s1              # i < length ?
        beq     $t0, $zero, p_probe_end
        nop                                # branch delay slot

        sll     $t0, $s3, 2                # byte offset = 4*i
        addu    $t0, $s0, $t0
        lw      $a0, 0($t0)                # signed item -> argument
        jal     p_probe_magnitude          # exactly one call per item
        nop                                # call delay slot

        addu    $s2, $s2, $v0              # sum += magnitude (mod 2^32)
        nop
        addiu   $s3, $s3, 1
        j       p_probe_loop
        nop                                # jump delay slot

p_probe_end:
        move    $v0, $s2                   # low 32 result bits

        lw      $s3,   4($sp)
        lw      $s2,   8($sp)
        lw      $s1,  12($sp)
        lw      $s0,  16($sp)
        lw      $ra,  20($sp)
        addiu   $sp, $sp, 24               # restore 8-byte-aligned stack
        jr      $ra
        nop                                # return delay slot

# ------------------------------------------------------------------
# p_probe_magnitude : unsigned magnitude of a signed word
#   in :  $a0 = signed value in [-2147483648, 2147483647]
#   out:  $v0 = |value| as unsigned 32 bits
#   may clobber caller-saved registers
# ------------------------------------------------------------------
p_probe_magnitude:
        sra     $t0, $a0, 31               # mask = -1 if negative else 0
        xor     $v0, $a0, $t0              # value ^ mask
        subu    $v0, $v0, $t0              # (value ^ mask) - mask
        jr      $ra
        nop                                # return delay slot