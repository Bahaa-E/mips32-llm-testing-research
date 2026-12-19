probe:
# -------------------------------------------------------------------------
# probe: sum every positive item of a read-only word array, modulo 2^32
#   in : $a0 = base address of the word array (never written)
#        $a1 = item count, 0..16
#   out: $v0 = low 32 bits of the sum
#   uses: positive($a0) -> $v0 = max(0, item), called exactly once per item
#   keeps: $ra, $s0-$s7, $fp, $gp, and the caller's 8-byte-aligned $sp
# -------------------------------------------------------------------------
        addiu   $sp, $sp, -16          # 16-byte frame: $sp stays 8-byte aligned
        sw      $ra, 12($sp)           # caller return path
        sw      $s0,  8($sp)           # cursor into the array
        sw      $s1,  4($sp)           # items still to process
        sw      $s2,  0($sp)           # running total (mod 2^32)
        nop

        move    $s0, $a0               # cursor = array base (read-only source)
        move    $s1, $a1               # count
        move    $s2, $zero             # total = 0

        beq     $s1, $zero, p_probe_done   # empty array -> total stays 0
        nop

p_probe_loop:                          # invariant: $s1 > 0 items remain
        lw      $a0, 0($s0)            # fetch signed item (word load only)
        jal     positive               # $v0 = max(0, item); may clobber $t*, $a*, $v*
        nop
        addu    $s2, $s2, $v0          # total = total + item, wraps mod 2^32
        addiu   $s0, $s0, 4            # advance to the next word
        addiu   $s1, $s1, -1           # one item consumed
        bne     $s1, $zero, p_probe_loop
        nop

p_probe_done:
        move    $v0, $s2               # low 32 result bits

        lw      $s2,  0($sp)           # restore saved registers
        lw      $s1,  4($sp)
        lw      $s0,  8($sp)
        lw      $ra, 12($sp)           # restore caller return path
        addiu   $sp, $sp, 16           # restore 8-byte-aligned stack
        jr      $ra
        nop