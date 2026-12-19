probe:
# ------------------------------------------------------------------
# probe:  returns  sum( (i+1) * a[i] )  mod 2^32   for i = 0 .. n-1
#   in :  $a0 = base address of read-only word array
#         $a1 = element count (0 .. 16)
#   out:  $v0 = low 32 bits of the sum
#   each item is multiplied by the supplied helper lowmul:
#         $a0 = a[i] , $a1 = i+1  ->  $v0 = low word of the product
#   preserves $s0-$s7, $fp, $gp, $ra and the 8-byte aligned stack
# ------------------------------------------------------------------

# ---- prologue: 24 bytes keeps $sp 8-byte aligned ----
    addiu   $sp, $sp, -24
    sw      $ra, 16($sp)
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)

    move    $s0, $a0              # array base (never written)
    move    $s1, $a1              # length
    li      $s2, 0                # running total, low 32 bits
    li      $s3, 0                # one-based item counter

p_probe_loop:
    beq     $s3, $s1, p_probe_end # length 0 (or done) -> exit
    nop                           # delay slot

    addiu   $s3, $s3, 1           # counter = i+1
    sll     $t0, $s3, 2           # byte offset = (i+1)*4
    addu    $t1, $s0, $t0         # address of a[i]
    lw      $a0, 0($t1)           # argument 0: the item a[i]
    move    $a1, $s3              # argument 1: one-based index
    jal     lowmul                # $v0 = low word of (i+1)*a[i]
    nop                           # delay slot

    addu    $s2, $s2, $v0         # accumulate, wraps mod 2^32
    j       p_probe_loop
    nop                           # delay slot

p_probe_end:
    move    $v0, $s2              # result

# ---- epilogue ----
    lw      $s3, 12($sp)
    lw      $s2, 8($sp)
    lw      $s1, 4($sp)
    lw      $s0, 0($sp)
    lw      $ra, 16($sp)
    addiu   $sp, $sp, 24          # restore caller's 8-byte aligned stack
    jr      $ra
    nop                           # delay slot