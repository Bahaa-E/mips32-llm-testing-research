# ------------------------------------------------------------------
# probe : sum (i+1)*a[i]  (i = 0 .. n-1), low 32 bits, mod 2^32
#
#   in :  $a0 = base address of read-only word array a[]
#         $a1 = n, element count (0 .. 16)
#   out:  $v0 = low 32 bits of the sum
#
#   clobbers only caller-saved state; $s0-$s7, $fp, $gp are saved /
#   restored (only $s0-$s3 are actually used, the rest are never
#   written).  Stack frame is a multiple of 8 bytes, so the 8-byte
#   alignment of $sp seen at entry is restored on exit.
#   lowmul is assumed to clobber $a0-$a3, $v0-$v1, $t0-$t9 and $ra,
#   therefore all loop state lives in saved $s registers.
# ------------------------------------------------------------------
probe:
    addiu   $sp, $sp, -32          # 32-byte frame (8-byte aligned)
    sw      $ra,  28($sp)          # caller return path
    sw      $s0,  24($sp)
    sw      $s1,  20($sp)
    sw      $s2,  16($sp)
    sw      $s3,  12($sp)

    move    $s0, $a0               # $s0 = cursor into the word array
    move    $s1, $a1               # $s1 = items remaining
    li      $s2, 0                 # $s2 = running sum (wraps mod 2^32)
    li      $s3, 0                 # $s3 = one-based item counter

p_loop:
    beq     $s1, $zero, p_done     # n == 0 or all items consumed
    nop
    addiu   $s3, $s3, 1            # one-based index (i+1)
    lw      $a0, 0($s0)            # a[i]  (array is read-only)
    move    $a1, $s3               # one-based index argument
    jal     lowmul                 # $v0 = low 32 bits of (i+1)*a[i]
    nop
    addu    $s2, $s2, $v0          # accumulate; natural mod 2^32 wrap
    addiu   $s0, $s0, 4            # advance to next word
    addiu   $s1, $s1, -1           # one fewer item
    j       p_loop                 # next item
    nop

p_done:
    move    $v0, $s2               # low 32 result bits

    lw      $s3, 12($sp)           # restore saved registers
    lw      $s2, 16($sp)
    lw      $s1, 20($sp)
    lw      $s0, 24($sp)
    lw      $ra, 28($sp)           # restore caller return path
    addiu   $sp, $sp, 32           # restore 8-byte-aligned stack
    jr      $ra
    nop