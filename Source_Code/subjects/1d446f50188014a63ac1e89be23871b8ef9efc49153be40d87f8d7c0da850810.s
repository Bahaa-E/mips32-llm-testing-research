# probe -- sum the positive elements of a read-only word array, mod 2^32
#   in :  $a0 = base address of word array (read-only)
#         $a1 = element count, 0..16
#   out:  $v0 = low 32 bits of the sum of max(0, item) over all items
#   uses: helper  positive  ($a0 = item -> $v0 = max(0,item))
#   frame is 24 bytes so $sp stays 8-byte aligned across the jal

probe:
        addiu   $sp, $sp, -24        # allocate frame (24 keeps 8-byte alignment)
        sw      $ra,  20($sp)        # save caller return path
        sw      $s0,  16($sp)        # save the saved-registers we borrow
        sw      $s1,  12($sp)
        sw      $s2,   8($sp)
        sw      $s3,   4($sp)

        move    $s0, $a0             # $s0 = array base (never written)
        move    $s1, $a1             # $s1 = length n
        move    $s2, $zero           # $s2 = running total (wraps mod 2^32)
        move    $s3, $zero           # $s3 = index i

p_probe_loop:
        slt     $t0, $s3, $s1        # $t0 = (i < n) ? 1 : 0
        beq     $t0, $zero, p_probe_end
        nop                          # branch delay slot

        sll     $t1, $s3, 2          # byte offset = 4*i
        addu    $t2, $s0, $t1        # address of a[i]
        lw      $a0, 0($t2)          # argument: signed item
        jal     positive             # exactly one call per item
        nop                          # jump delay slot

        addu    $s2, $s2, $v0        # total += max(0,item), low 32 bits only
        addiu   $s3, $s3, 1          # i++
        j       p_probe_loop
        nop                          # jump delay slot

p_probe_end:
        addu    $v0, $s2, $zero      # return value = accumulated total

        lw      $s3,   4($sp)        # restore borrowed saved-registers
        lw      $s2,   8($sp)
        lw      $s1,  12($sp)
        lw      $s0,  16($sp)
        lw      $ra,  20($sp)        # restore caller return path
        addiu   $sp, $sp, 24         # restore 8-byte-aligned stack pointer
        jr      $ra
        nop                          # jump delay slot