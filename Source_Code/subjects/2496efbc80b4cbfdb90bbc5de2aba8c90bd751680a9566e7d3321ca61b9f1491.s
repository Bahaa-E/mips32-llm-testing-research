probe:
# ------------------------------------------------------------------
# probe : sum of a read-only word array, taken modulo 2^32
#
#   in :  $a0 = base address of the word array (read-only)
#         $a1 = element count, 0 .. 16
#   out:  $v0 = low 32 bits of the sum
#
#   clobbers : $t0, $t1, $t2   (caller-saved only)
#   preserves : $s0-$s7, $fp, $gp, $ra
#   stack     : leaf routine, $sp is never touched, so the caller's
#               8-byte-aligned frame is returned untouched
#   return    : plain $ra jump, no call/return path changes
#
#   All wrapping arithmetic uses the unsigned forms (addu/sll/addiu)
#   so no overflow exception can be raised; the result is the low
#   32 bits by construction.
# ------------------------------------------------------------------

        li      $v0, 0                        # accumulator = 0
        beq     $a1, $zero, p_probe_done      # length 0 -> sum is 0
        nop                                   # branch delay slot

        sll     $t1, $a1, 2                   # byte size = count * 4
        addu    $t0, $a0, $t1                 # $t0 = one past last element

p_probe_loop:
        addiu   $t0, $t0, -4                  # step back to current element
        lw      $t2, 0($t0)                   # fetch signed word element
        addu    $v0, $v0, $t2                 # accumulate, wraps mod 2^32
        bne     $t0, $a0, p_probe_loop        # elements remaining?
        nop                                   # branch delay slot

p_probe_done:
        jr      $ra                           # back to the caller
        nop                                   # branch delay slot