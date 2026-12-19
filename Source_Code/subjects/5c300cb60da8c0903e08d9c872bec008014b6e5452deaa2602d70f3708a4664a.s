probe:
# ---------------------------------------------------------------
# probe($a0 = base of array A, $a1 = base of array B, $a2 = length)
#   -> $v0 = number of indices i with A[i] == B[i]   (low 32 bits)
# Arrays are read-only; length is 0..16.
# Preserves $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned $sp.
# ---------------------------------------------------------------
    addiu   $sp, $sp, -16          # 16-byte frame: keeps $sp 8-byte aligned
    sw      $ra, 12($sp)           # save caller return path
    sw      $s0, 8($sp)            # save saved-register usage
    sw      $s1, 4($sp)
    sw      $s2, 0($sp)

    move    $s0, $a0               # $s0 = cursor into array A
    move    $s1, $a1               # $s1 = cursor into array B
    move    $s2, $a2               # $s2 = remaining element count
    move    $v0, $zero             # $v0 = match counter

p_probe_loop:
    beq     $s2, $zero, p_probe_done   # count exhausted -> finish
    nop                                 # branch delay slot

    lw      $t0, 0($s0)                 # A[i]
    lw      $t1, 0($s1)                 # B[i]
    addiu   $s0, $s0, 4                 # advance A cursor (word size)
    addiu   $s1, $s1, 4                 # advance B cursor (word size)

    bne     $t0, $t1, p_probe_next      # words differ -> skip increment
    nop                                 # branch delay slot

    addiu   $v0, $v0, 1                 # words equal -> count it
p_probe_next:
    addiu   $s2, $s2, -1                # one fewer element to test
    j       p_probe_loop                # next index
    nop                                 # jump delay slot

p_probe_done:
    lw      $s0, 8($sp)                 # restore saved registers
    lw      $s1, 4($sp)
    lw      $s2, 0($sp)
    lw      $ra, 12($sp)                # restore caller return path
    addiu   $sp, $sp, 16                # pop frame, $sp 8-byte aligned again
    jr      $ra                         # return to caller
    nop                                 # jump-register delay slot