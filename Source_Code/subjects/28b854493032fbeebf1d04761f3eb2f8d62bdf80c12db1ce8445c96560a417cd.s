probe:
# ---------------------------------------------------------------------
# probe -- sum of a read-only word array, modulo 2^32
#
#   in :  $a0 = base address of a[0 .. n-1]   (word array, read-only)
#         $a1 = n, element count, 0 <= n <= 16
#   out:  $v0 = low 32 bits of the running sum
#
#   Clobbers only caller-saved temporaries $t0, $t1, $t2.
#   $s0-$s7, $fp, $gp, $ra are never written, and $sp is never touched,
#   so the caller's 8-byte-aligned stack frame and return path survive.
#   The loop carries its state in temporaries, so no stack frame is
#   needed at all (nothing to save, nothing to restore).
#
#   Every control transfer is followed by an explicit nop so the routine
#   behaves identically with or without delay-slot filling.
# ---------------------------------------------------------------------

        move    $v0, $zero           # accumulator <- 0
        beq     $a1, $zero, p_ret    # n == 0 : the sum is 0
        nop                          # delay-slot filler

        sll     $t0, $a1, 2          # byte size = 4 * n
        addu    $t0, $a0, $t0        # $t0 = end pointer = &a[n]
        move    $t1, $a0             # $t1 = cursor pointer = &a[0]

p_loop:
        lw      $t2, 0($t1)          # $t2 = a[i]  (signed, sign is irrelevant)
        addu    $v0, $v0, $t2        # wrapping 32-bit add == sum mod 2^32
        addiu   $t1, $t1, 4          # advance one word toward the end
        bne     $t1, $t0, p_loop     # repeat until the cursor reaches &a[n]
        nop                          # delay-slot filler

p_ret:
        jr      $ra                  # hand control back to the caller
        nop                          # delay-slot filler