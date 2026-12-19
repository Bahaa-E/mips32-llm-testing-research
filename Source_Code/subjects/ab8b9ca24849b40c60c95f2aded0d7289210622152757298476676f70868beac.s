probe:
# ------------------------------------------------------------------
# probe -- sum of magnitudes of a read-only word array, mod 2^32
#
#   in : $a0 = base address of the word array (read-only, never written)
#        $a1 = element count, 0 .. 16
#        $a2 = address of the supplied magnitude helper
#              (helper contract: item in $a0 -> unsigned magnitude in $v0)
#   out: $v0 = low 32 bits of the sum of the magnitudes
#
#   frame: 24 bytes, 8-byte aligned, $sp restored exactly
#   saved: $ra, $s0-$s4 ; $s5-$s7, $fp, $gp are never touched
#   the helper may clobber any caller-saved register, so every value
#   that must survive a call lives in a callee-saved register or on
#   the stack, and $a0 is re-loaded from memory before each call.
# ------------------------------------------------------------------
    addiu   $sp, $sp, -24          # 8-byte aligned frame
    sw      $ra, 20($sp)           # caller return path
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)
    sw      $s4, 0($sp)

    move    $s0, $a0               # $s0 = cursor into the array
    move    $s4, $a0               # $s4 = end pointer (exclusive)
    move    $s2, $a2               # $s2 = magnitude helper address
    move    $s3, $zero             # $s3 = running sum, starts at 0
    sll     $s1, $a1, 2            # byte count = 4 * length
    addu    $s4, $s4, $s1          # end = base + 4 * length
    beq     $s0, $s4, p_done       # length 0 -> result 0
    nop

p_loop:
    lw      $a0, 0($s0)            # signed element, read-only access
    addiu   $s0, $s0, 4            # advance cursor before the call
    jalr    $s2                    # exactly one call per item
    nop                            # explicit delay-slot filler
    addu    $s3, $s3, $v0          # sum += magnitude (wraps mod 2^32)
    bne     $s0, $s4, p_loop       # more items?
    nop                            # explicit delay-slot filler

p_done:
    move    $v0, $s3               # low 32 result bits
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    lw      $s4, 0($sp)
    addiu   $sp, $sp, 24           # restore 8-byte-aligned stack
    jr      $ra                    # back to the caller
    nop                            # explicit delay-slot filler