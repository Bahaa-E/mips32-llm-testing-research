# ------------------------------------------------------------------
# probe: count strict rises between adjacent elements of a word array
#
#   in :  $a0 = base address of read-only word array (may be unused
#          when $a1 == 0)
#          $a1 = element count, 0 .. 16
#   out:  $v0 = low 32 bits of the number of indices i with
#               a[i] > a[i-1]   (signed comparison)
#
#   clobbers only caller-saved temporaries ($v0, $t0 .. $t5);
#   $s0-$s7, $fp, $gp, $sp and $ra are never written, so the
#   8-byte-aligned stack and the caller return path are intact.
#   No stack frame is needed, hence no save/restore traffic.
# ------------------------------------------------------------------
probe:
        li      $v0, 0                  # $v0 = running count of rises
        li      $t0, 1                  # $t0 = i, index of the right element
        slt     $t1, $t0, $a1           # $t1 = (i < n) ? 1 : 0
        beq     $t1, $zero, p_done      # n == 0 or n == 1 -> count stays 0
        nop                             # explicit delay-slot filler

p_loop:
        sll     $t2, $t0, 2             # $t2 = i * 4  (word offset)
        add     $t2, $a0, $t2           # $t2 = address of a[i]
        lw      $t3, 0($t2)             # $t3 = a[i]      (read-only load)
        lw      $t4, -4($t2)            # $t4 = a[i-1]    (read-only load)
        slt     $t5, $t4, $t3           # $t5 = 1 iff a[i-1] < a[i] (signed)
        add     $v0, $v0, $t5           # accumulate the strict rise
        addi    $t0, $t0, 1             # i = i + 1
        slt     $t1, $t0, $a1           # $t1 = (i < n) ? 1 : 0
        bne     $t1, $zero, p_loop      # keep scanning while i < n
        nop                             # explicit delay-slot filler

p_done:
        jr      $ra                     # return to caller
        nop                             # explicit delay-slot filler