probe:                          # in: $a0 = read-only word array base,
                                #     $a1 = element count (0..16),
                                #     $a2 = address of supplied "magnitude" helper
                                #         (in: $a0 = signed element, out: $v0 = |x|)
    addiu   $sp, $sp, -24       # 24 bytes: keeps $sp 8-byte aligned
    sw      $ra, 20($sp)        # save caller return path
    sw      $s0, 16($sp)        # $s0 = array base
    sw      $s1, 12($sp)        # $s1 = element count
    sw      $s2,  8($sp)        # $s2 = magnitude routine address
    sw      $s3,  4($sp)        # $s3 = loop index
    sw      $s4,  0($sp)        # $s4 = running total

    move    $s0, $a0
    move    $s1, $a1
    move    $s2, $a2
    move    $s3, $zero          # index = 0
    move    $s4, $zero          # total = 0

p_probe_loop:                   # state lives in $s-registers because the
                                # helper may clobber all caller-saved regs
    slt     $t0, $s3, $s1       # $t0 = (index < count)
    beq     $t0, $zero, p_probe_end
    nop                         # delay slot

    sll     $t1, $s3, 2         # byte offset = index * 4
    addu    $t1, $s0, $t1       # address of element (array is read-only)
    lw      $a0, 0($t1)         # signed element -> argument register $a0
    jalr    $s2                 # call magnitude(element) exactly once
    nop                         # delay slot

    addu    $s4, $s4, $v0       # total = (total + |x|) mod 2^32
    addiu   $s3, $s3, 1         # index++
    j       p_probe_loop
    nop                         # delay slot

p_probe_end:                    # count == 0 falls straight through, $v0 = 0
    move    $v0, $s4            # low 32 bits of the sum

    lw      $ra, 20($sp)        # restore caller return path
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2,  8($sp)
    lw      $s3,  4($sp)
    lw      $s4,  0($sp)
    addiu   $sp, $sp, 24        # restore 8-byte-aligned stack pointer
    jr      $ra
    nop                         # delay slot