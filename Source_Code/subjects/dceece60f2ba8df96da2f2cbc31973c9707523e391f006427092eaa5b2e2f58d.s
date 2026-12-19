probe:
# =====================================================================
#  probe -- sum of magnitudes modulo 2^32
#
#  in :  $a0 = base address of a read-only word array (0 .. 16 items)
#        $a1 = number of items (0 .. 16)
#        $a2 = address of the supplied magnitude routine
#              contract: item passed in $a0, unsigned |item| returned in
#              $v0, invoked exactly once per item, may only clobber
#              caller-saved registers.
#  out:  $v0 = low 32 bits of the sum of the magnitudes
#
#  keeps: $s0-$s7, $fp, $gp, $ra, and $sp (8-byte aligned in and out)
#  note : the array is only ever read, never written
# =====================================================================

        addiu   $sp, $sp, -24          # 24 % 8 == 0, so $sp stays aligned
        sw      $ra,  20($sp)          # caller return path
        sw      $s0,  16($sp)
        sw      $s1,  12($sp)
        sw      $s2,   8($sp)
        sw      $s3,   4($sp)

        move    $s0, $a0               # $s0 = cursor into the array
        move    $s1, $a1               # $s1 = items still to process
        move    $s2, $a2               # $s2 = magnitude routine address
        li      $s3, 0                 # $s3 = running total (mod 2^32)

        bne     $s2, $zero, p_ready    # defensive: nothing supplied -> use
        nop                            #      the private magnitude below
        la      $s2, p_magnitude
p_ready:

p_loop:
        beq     $s1, $zero, p_done     # count 0 (or exhausted) -> finish
        nop

        lw      $a0, 0($s0)            # fetch item (read-only access)
        jalr    $s2                    # $v0 = unsigned magnitude of item
        nop                            # delay slot

        addu    $s3, $s3, $v0          # accumulate, wraps naturally mod 2^32
        addiu   $s0, $s0, 4            # next word
        addiu   $s1, $s1, -1           # one fewer item
        b       p_loop
        nop                            # delay slot

p_done:
        move    $v0, $s3               # low 32 result bits

        lw      $ra,  20($sp)          # restore caller state
        lw      $s0,  16($sp)
        lw      $s1,  12($sp)
        lw      $s2,   8($sp)
        lw      $s3,   4($sp)
        addiu   $sp, $sp, 24           # $sp back to its 8-byte-aligned value
        jr      $ra
        nop                            # delay slot

# ---------------------------------------------------------------------
#  p_magnitude -- private fallback magnitude routine (same contract as
#  the supplied one): item in $a0, unsigned magnitude in $v0.
#  |x| = (x ^ mask) - mask  with mask = x >> 31 (0 or 0xFFFFFFFF),
#  which also handles -2147483648 -> 2147483648 correctly.
# ---------------------------------------------------------------------
p_magnitude:
        sra     $t0, $a0, 31           # 0x00000000 if x >= 0, else all ones
        xor     $t1, $a0, $t0          # conditional complement
        subu    $v0, $t1, $t0          # conditional negate, unsigned result
        jr      $ra
        nop                            # delay slot