probe:                                                          # $a0 = word-array base, $a1 = length (0..16)
# ---------------------------------------------------------------------------
# Prologue: 8-byte-aligned frame, save caller return path and the callee-saved
# registers this routine actually uses.  $s2-$s7, $fp and $gp are never touched.
# ---------------------------------------------------------------------------
        addiu   $sp, $sp, -16               # 16 is a multiple of 8 -> $sp stays 8-byte aligned
        sw      $ra,  12($sp)               # caller return path
        sw      $s0,   8($sp)               # callee-saved: low cursor  (&a[i])
        sw      $s1,   4($sp)               # callee-saved: running count

        li      $s1, 0                      # count = 0
        slti    $t0, $a1, 2                 # $t0 = 1 when length < 2 (no adjacent pair exists)
        bne     $t0, $zero, p_ret           # length 0 or 1 -> answer is 0
        nop                                 # explicit nop after control transfer

        sll     $t0, $a1, 2                 # byte size = length * 4
        addu    $t2, $a0, $t0               # $t2 = end = base + length*4
        addiu   $t1, $a0, 4                 # $t1 = hi  = &a[1]
        move    $s0, $a0                    # $s0 = lo  = &a[0]

# ---------------------------------------------------------------------------
# Main scan: walk the adjacent pairs (a[i], a[i+1]) with two cursors.
# ---------------------------------------------------------------------------
p_loop:                                         # while (hi < end)
        sltu    $t3, $t1, $t2               # unsigned pointer comparison
        beq     $t3, $zero, p_ret           # hi reached end -> scanning finished
        nop                                 # explicit nop after control transfer

        lw      $t4, 0($s0)                 # a[i]
        lw      $t5, 0($t1)                 # a[i+1]
        slt     $t6, $t4, $t5               # signed compare: 1 iff a[i] < a[i+1] (strict rise)
        add     $s1, $s1, $t6               # count += rise
        addiu   $s0, $s0, 4                 # advance lo cursor
        addiu   $t1, $t1, 4                 # advance hi cursor
        b       p_loop                      # next adjacent pair
        nop                                 # explicit nop after control transfer

# ---------------------------------------------------------------------------
# Epilogue: result in $v0, restore callee-saves, stack and return path.
# ---------------------------------------------------------------------------
p_ret:
        move    $v0, $s1                    # low 32 bits of the rise count
        lw      $ra,  12($sp)               # restore caller return path
        lw      $s0,   8($sp)
        lw      $s1,   4($sp)
        addiu   $sp, $sp, 16                # restore 8-byte-aligned stack pointer
        jr      $ra                         # return to caller
        nop                                 # explicit nop after control transfer