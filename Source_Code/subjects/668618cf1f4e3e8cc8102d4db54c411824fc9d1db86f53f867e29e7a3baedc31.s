# probe: trailing zero-bit count (ctz) of a 32-bit word
#   in :  $a0 = value
#   out:  $v0 = number of low-order zero bits (32 when $a0 == 0)
#   uses only caller-saved temporaries ($t0,$t1); $s0-$s7, $fp, $gp,
#   $sp and $ra are never written, so no frame is created or restored.

probe:
        li      $v0, 32                 # default answer: input is all zeros
        beq     $a0, $zero, p_ret       # x == 0 -> return 32
        nop                             # delay slot

        move    $t0, $a0                # working copy of the word
        li      $v0, 0                  # running zero count

p_scan:
        andi    $t1, $t0, 1             # isolate current lowest bit
        bne     $t1, $zero, p_ret       # bit set -> count is final
        nop                             # delay slot

        srl     $t0, $t0, 1             # drop that (zero) bit
        addiu   $v0, $v0, 1             # one more trailing zero
        j       p_scan                  # keep scanning
        nop                             # delay slot

p_ret:
        jr      $ra                     # result already in $v0
        nop                             # delay slot