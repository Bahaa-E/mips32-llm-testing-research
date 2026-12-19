probe:
# ------------------------------------------------------------------
# probe($a0 = base of read-only word array, $a1 = length 0..16)
#   -> $v0 = (sum of max(0,item) over all items) mod 2^32
# Calls helper `positive` exactly once per element, item in $a0,
# result max(0,item) in $v0.
# ------------------------------------------------------------------

# ---- prologue: keep return path, callee-saved regs, 8-byte $sp ----
        addiu   $sp, $sp, -24         # 24 is a multiple of 8 -> alignment kept
        sw      $ra,  20($sp)         # caller return path
        sw      $s0,  16($sp)         # preserve callee-saved
        sw      $s1,  12($sp)
        sw      $s2,   8($sp)
        sw      $a0,   4($sp)         # p_base : array base (saved, $a0 is clobbered)
        sw      $a1,   0($sp)         # p_len  : element count (saved, $a1 is clobbered)
        # $gp and $fp are never written, so they need no save/restore

        lw      $s0,   4($sp)         # $s0 = cursor into the array
        lw      $s1,   0($sp)         # $s1 = elements remaining
        addu    $s2, $zero, $zero     # $s2 = running sum (low 32 bits)

# ---- loop: exactly one call to positive per element ----
p_loop:
        beq     $s1, $zero, p_done    # count exhausted (also handles length 0)
        nop                           # explicit delay-slot nop

        lw      $a0, 0($s0)           # raw signed word -> argument register
        addiu   $s0, $s0, 4           # advance to next word
        addiu   $s1, $s1, -1          # one fewer element

        jal     positive              # $v0 = max(0, item); helper may clobber
        nop                           # explicit delay-slot nop
                                      # caller-saved regs, so nothing is kept
                                      # in $t0-$t9 / $a0-$a3 / $v0 across it

        addu    $s2, $s2, $v0         # accumulate, wrapping mod 2^32

        j       p_loop                # next element
        nop                           # explicit delay-slot nop

p_done:
        addu    $v0, $s2, $zero       # low 32 result bits

# ---- epilogue: restore state and hand control back ----
        lw      $ra,  20($sp)
        lw      $s0,  16($sp)
        lw      $s1,  12($sp)
        lw      $s2,   8($sp)
        addiu   $sp, $sp, 24          # $sp back to its 8-byte-aligned entry value
        jr      $ra
        nop                           # explicit delay-slot nop