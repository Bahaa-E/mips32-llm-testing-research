probe:
# ------------------------------------------------------------------
# probe : sum of magnitudes, modulo 2^32
#
#   $a0 = base address of a READ-ONLY word array (never written)
#   $a1 = element count, 0 .. 16
#   $a2 = address of the supplied magnitude helper
#         contract: element in $a0  ->  unsigned magnitude in $v0
#         (helper may clobber all caller-saved registers)
#
#   returns : low 32 bits of the sum in $v0
#   preserves: $s0-$s7, $fp, $gp, $ra, 8-byte-aligned $sp
#   uses only private labels p_*, no syscalls / I/O / static data
# ------------------------------------------------------------------

    addiu   $sp, $sp, -24          # 24 is a multiple of 8 -> alignment kept
    sw      $ra,  20($sp)
    sw      $s0,  16($sp)          # $s0 = array base
    sw      $s1,  12($sp)          # $s1 = length
    sw      $s2,   8($sp)          # $s2 = running sum
    sw      $s3,   4($sp)          # $s3 = magnitude helper address
    sw      $s4,   0($sp)          # $s4 = loop index

    move    $s0, $a0               # stash arguments (helpers clobber $a0-$a3)
    move    $s1, $a1
    move    $s3, $a2
    li      $s2, 0                 # sum  = 0
    li      $s4, 0                 # i    = 0

p_probe_loop:
    slt     $t0, $s4, $s1          # i < length ?
    beq     $t0, $zero, p_probe_done
    nop                            # explicit delay-slot nop

    sll     $t0, $s4, 2            # byte offset = i * 4
    addu    $t0, $s0, $t0
    lw      $a0, 0($t0)            # read element (signed word, read-only)

    jalr    $s3                    # exactly one call per item
    nop                            # explicit delay-slot nop

    addu    $s2, $s2, $v0          # accumulate; wraps naturally mod 2^32
    addiu   $s4, $s4, 1
    j       p_probe_loop
    nop                            # explicit delay-slot nop

p_probe_done:
    move    $v0, $s2               # low 32 result bits

p_probe_exit:
    lw      $s4,   0($sp)
    lw      $s3,   4($sp)
    lw      $s2,   8($sp)
    lw      $s1,  12($sp)
    lw      $s0,  16($sp)
    lw      $ra,  20($sp)
    addiu   $sp, $sp, 24           # restore caller's 8-byte-aligned stack
    jr      $ra                    # caller return path
    nop                            # explicit delay-slot nop