probe:
# ---------------------------------------------------------------------------
# probe: sum, modulo 2^32, of the positive elements of a read-only word array
#   in : $a0 = base address of the word array (read-only)
#        $a1 = element count, 0..16
#   out: $v0 = low 32 bits of sum over items of max(0, item)
#   helper: positive($a0) -> $v0 = max(0, item), called exactly once per item
#   uses only $s0-$s3 (saved/restored) plus caller-saved temporaries
# ---------------------------------------------------------------------------
        addiu   $sp, $sp, -24         # 8-byte aligned frame
        sw      $s0, 0($sp)
        sw      $s1, 4($sp)
        sw      $s2, 8($sp)
        sw      $s3, 12($sp)
        sw      $ra, 20($sp)

        move    $s0, $a0              # array base pointer
        move    $s1, $a1              # element count (0..16)
        move    $s2, $zero            # index i = 0
        move    $s3, $zero            # running sum, wraps mod 2^32

p_probe_loop:
        sltu    $t0, $s2, $s1         # i < n ?   (both non-negative)
        beq     $t0, $zero, p_probe_done
        nop

        sll     $t1, $s2, 2           # byte offset = 4*i
        addu    $t1, $t1, $s0         # address of current element
        lw      $t2, 0($t1)           # signed item
        move    $a0, $t2              # helper argument
        jal     positive              # $v0 = max(0, item)
        nop

        addu    $s3, $s3, $v0         # accumulate low 32 bits only
        addiu   $s2, $s2, 1           # ++i
        j       p_probe_loop
        nop

p_probe_done:
        move    $v0, $s3              # return low 32 bits of the sum

        lw      $ra, 20($sp)          # restore caller return path
        lw      $s3, 12($sp)
        lw      $s2, 8($sp)
        lw      $s1, 4($sp)
        lw      $s0, 0($sp)
        addiu   $sp, $sp, 24          # restore 8-byte aligned stack
        jr      $ra
        nop