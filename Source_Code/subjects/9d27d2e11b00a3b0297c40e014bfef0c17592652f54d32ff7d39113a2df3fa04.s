# ---------------------------------------------------------------------------
# probe: sum the "positive" images of a read-only word array, modulo 2^32
#
#   in :  $a0 = base address of word array (read-only, may be empty)
#         $a1 = element count, 0 .. 16
#   out:  $v0 = low 32 bits of the sum of positive(item) for every item
#
#   clobbers only caller-saved registers of probe's caller, plus $s0-$s2
#   which are saved/restored here.  $s0-$s7, $fp, $gp, the 8-byte aligned
#   stack pointer and the return path are preserved.
#
#   Each element is handed to the helper `positive` exactly once, in $a0,
#   and its result is read back from $v0.
# ---------------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -16             # 16 bytes: keeps $sp 8-byte aligned
        sw      $ra, 12($sp)              # save return path
        sw      $s0,  8($sp)              # save the $s registers we reuse
        sw      $s1,  4($sp)
        sw      $s2,  0($sp)

        move    $s0, $a0                  # $s0 = current array cursor
        move    $s1, $a1                  # $s1 = remaining element count
        li      $s2, 0                    # $s2 = running total (mod 2^32)

p_probe_loop:
        beq     $s1, $zero, p_probe_done  # count 0 (or exhausted) -> finish
        nop                               # explicit delay-slot nop

        lw      $t0, 0($s0)               # fetch raw signed element
        move    $a0, $t0                  # argument: the item itself
        jal     positive                  # $v0 = max(0, item)
        nop                               # explicit delay-slot nop

        addu    $s2, $s2, $v0             # accumulate low 32 bits (wraps)
        nop

        addiu   $s0, $s0, 4               # next word
        addiu   $s1, $s1, -1              # one fewer element
        j       p_probe_loop              # unconditional back edge
        nop                               # explicit delay-slot nop

p_probe_done:
        move    $v0, $s2                  # low-32 result

        lw      $s2,  0($sp)              # restore saved $s registers
        lw      $s1,  4($sp)
        lw      $s0,  8($sp)
        lw      $ra, 12($sp)              # restore return path
        addiu   $sp, $sp, 16              # stack back to 8-byte alignment
        jr      $ra                       # return to caller
        nop                               # explicit delay-slot nop