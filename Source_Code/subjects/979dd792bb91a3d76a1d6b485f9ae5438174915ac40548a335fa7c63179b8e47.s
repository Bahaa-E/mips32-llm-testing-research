probe:
# ------------------------------------------------------------------
# probe:  returns  sum( (i+1) * a[i] )  mod 2^32 ,  i = 0 .. n-1
#   in :  $a0 = base address of read-only word array a[]
#         $a1 = n  (0 <= n <= 16)
#   out:  $v0 = low 32 bits of the sum
#   uses: lowmul($a0 = item, $a1 = one-based index) -> $v0 = low word
#   only caller-saved state is used; $s0-$s7, $fp, $gp are untouched
# ------------------------------------------------------------------

# ---- prologue: 8-byte aligned frame, save caller return path ----
    addiu   $sp, $sp, -24          # 24 is a multiple of 8 -> $sp stays aligned
    sw      $ra, 20($sp)           # caller return path
    sw      $a0, 0($sp)            # array base (never written)
    sw      $a1, 4($sp)            # element count n
    sw      $zero, 8($sp)          # i = 0
    sw      $zero, 12($sp)         # acc = 0

# ---- main loop: one lowmul call per item ----
p_loop:
    lw      $t0, 8($sp)            # i
    lw      $t1, 4($sp)            # n
    beq     $t0, $t1, p_done       # i == n  ->  all items done
    nop                            # branch delay slot

    lw      $t2, 0($sp)            # base
    sll     $t3, $t0, 2            # i * 4  (word offset)
    addu    $t2, $t2, $t3          # &a[i]
    lw      $a0, 0($t2)            # item = a[i]  (signed word, read only)
    addiu   $a1, $t0, 1            # one-based index = i + 1
    jal     lowmul                 # $v0 = low 32 bits of (i+1) * a[i]
    nop                            # call delay slot

    lw      $t4, 12($sp)           # acc
    addu    $t4, $t4, $v0          # acc = acc + product  (mod 2^32)
    sw      $t4, 12($sp)           # keep acc across the next call
    addiu   $t0, $t0, 1            # i++
    sw      $t0, 8($sp)            # keep i across the next call
    j       p_loop
    nop                            # jump delay slot

# ---- epilogue ----
p_done:
    lw      $v0, 12($sp)           # result: low 32 bits of the sum
    lw      $ra, 20($sp)           # restore caller return path
    addiu   $sp, $sp, 24           # restore 8-byte aligned stack
    jr      $ra
    nop                            # return delay slot