# ------------------------------------------------------------------
# probe : sum of positive elements of a read-only word array, mod 2^32
#
#   in :  $a0 = base address of word array (read-only)
#         $a1 = element count, 0 .. 16
#   out:  $v0 = low 32 bits of the sum of max(0, item) over all items
#   side: calls helper  positive($a0) -> $v0 = max(0, $a0)
#         exactly once per element, in array order
#
#   preserves : $ra, $s0-$s7, $fp, $gp, 8-byte-aligned $sp
#   clobbers  : caller-saved registers only ($a0-$a3, $t0-$t9, $v0, $v1)
# ------------------------------------------------------------------

probe:
        addiu   $sp, $sp, -16              # 16 bytes -> keeps $sp 8-byte aligned
        sw      $ra,  0($sp)               # save return path
        sw      $s0,  4($sp)
        sw      $s1,  8($sp)
        sw      $s2, 12($sp)

        move    $s0, $a0                   # $s0 = cursor into the array
        move    $s1, $a1                   # $s1 = remaining element count
        li      $s2, 0                     # $s2 = running sum (wraps mod 2^32)

p_probe_loop:
        beq     $s1, $zero, p_probe_done   # count == 0 -> nothing left
        nop                                # explicit delay-slot filler

        lw      $a0, 0($s0)                # fetch item (read-only load)
        addiu   $s0, $s0, 4                # advance cursor by one word
        addiu   $s1, $s1, -1               # one fewer element

        jal     positive                   # $v0 = max(0, item)
        nop                                # explicit delay-slot filler

        addu    $s2, $s2, $v0              # accumulate low 32 bits (mod 2^32)

        j       p_probe_loop               # next element
        nop                                # explicit delay-slot filler

p_probe_done:
        move    $v0, $s2                   # return low 32 result bits

        lw      $ra,  0($sp)               # restore caller state
        lw      $s0,  4($sp)
        lw      $s1,  8($sp)
        lw      $s2, 12($sp)
        addiu   $sp, $sp, 16               # restore 8-byte-aligned stack
        jr      $ra                        # back to caller
        nop                                # explicit delay-slot filler