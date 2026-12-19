probe:
# ------------------------------------------------------------------
# probe($a0 = base of read-only word array, $a1 = length 0..16)
#   for each element: $v0 = positive(element)   (max(0, element))
#   returns in $v0 the sum of those values, low 32 bits (mod 2^32)
# ------------------------------------------------------------------

# ---- prologue: doubleword-aligned frame, save return path + $s regs ----
        addiu   $sp, $sp, -24          # 24 keeps $sp 8-byte aligned
        sw      $ra, 20($sp)           # caller return path
        sw      $s0, 16($sp)
        sw      $s1, 12($sp)
        sw      $s2,  8($sp)
        sw      $s3,  4($sp)

        move    $s0, $a0               # array base (read-only)
        move    $s1, $a1               # element count
        li      $s2, 0                 # item index
        li      $s3, 0                 # running sum (mod 2^32)

p_probe_loop:
        slt     $t0, $s2, $s1          # index < length ?
        beq     $t0, $zero, p_probe_done
        nop
        sll     $t1, $s2, 2            # byte offset = index * 4
        addu    $t1, $s0, $t1
        lw      $a0, 0($t1)            # signed element -> argument
        jal     positive               # $v0 = max(0, item)  [exactly once per item]
        nop
        addu    $s3, $s3, $v0          # accumulate low 32 bits
        addiu   $s2, $s2, 1
        j       p_probe_loop
        nop

p_probe_done:
        move    $v0, $s3               # result: sum of positives, mod 2^32

# ---- epilogue: restore saved state and aligned stack ----
        lw      $ra, 20($sp)
        lw      $s0, 16($sp)
        lw      $s1, 12($sp)
        lw      $s2,  8($sp)
        lw      $s3,  4($sp)
        addiu   $sp, $sp, 24           # $sp back to 8-byte alignment
        jr      $ra
        nop