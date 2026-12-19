probe:
# ------------------------------------------------------------------
# probe($a0 = base of read-only word array, $a1 = length 0..16)
#   calls positive(item) once per element, $v0 = max(0,item)
#   returns in $v0 the sum of those values modulo 2^32
#   preserves $s0-$s7, $fp, $gp; $sp stays 8-byte aligned
# ------------------------------------------------------------------

        addiu   $sp, $sp, -16               # 16-byte frame: alignment preserved
        sw      $ra,  12($sp)               # keep caller return path
        sw      $s0,   8($sp)               # saved-register discipline
        sw      $s1,   4($sp)
        sw      $s2,   0($sp)

        move    $s0, $a0                    # $s0 = cursor into the array
        move    $s1, $a1                    # $s1 = items remaining
        move    $s2, $zero                  # $s2 = running sum (wraps mod 2^32)

        beq     $s1, $zero, p_done          # length 0 -> result 0
        nop

p_loop:
        lw      $a0, 0($s0)                 # signed element, exactly one call each
        jal     positive                    # $v0 = max(0,item); may clobber caller-saved
        nop                                 # explicit delay-slot filler
        addu    $s2, $s2, $v0               # accumulate low 32 bits only
        addiu   $s0, $s0, 4                 # advance to next word
        addiu   $s1, $s1, -1                # one item consumed
        bne     $s1, $zero, p_loop          # loop while items remain
        nop

p_done:
        move    $v0, $s2                    # return value = low 32 bits of sum

        lw      $s2,  0($sp)                # restore saved registers
        lw      $s1,  4($sp)
        lw      $s0,  8($sp)
        lw      $ra, 12($sp)
        addiu   $sp, $sp, 16                # stack back to 8-byte-aligned entry value
        jr      $ra                         # return to caller
        nop