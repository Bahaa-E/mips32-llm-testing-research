probe:
# ------------------------------------------------------------------
# probe : $v0 = ( a[0] + a[1] + ... + a[$a1-1] ) mod 2^32
#   $a0 = base address of the read-only word array (never written)
#   $a1 = element count, 0 <= $a1 <= 16
#
# Leaf routine: only caller-saved temporaries ($t0-$t2, $v0) are used,
# so $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned $sp are left
# exactly as they were found; the caller's return path is untouched.
# ------------------------------------------------------------------
        li      $v0, 0                # $v0 = running sum (wraps mod 2^32)
        beq     $a1, $zero, p_probe_done
        nop                           # explicit nop after control transfer
        li      $t0, 0                # $t0 = index i = 0
        move    $t1, $a0              # $t1 = &a[i] (read-only cursor)
p_probe_loop:
        lw      $t2, 0($t1)           # load element (signed value, mod 2^32 add)
        addu    $v0, $v0, $t2         # accumulate, low 32 bits kept
        addiu   $t1, $t1, 4           # advance to next word
        addiu   $t0, $t0, 1           # i = i + 1
        bne     $t0, $a1, p_probe_loop
        nop                           # explicit nop after control transfer
p_probe_done:
        jr      $ra                   # return to caller, $v0 holds result
        nop                           # explicit nop after control transfer