# ------------------------------------------------------------------
# probe : count strict rises between adjacent elements
#   in   $a0 = base address of word array (read only)
#        $a1 = length, 0 .. 16
#   out  $v0 = number of indices i, 0 <= i <= n-2, with a[i+1] > a[i]
#
# Only caller-saved temporaries ($t0-$t6, $v0) are touched, so
# $s0-$s7, $fp, $gp and the 8-byte-aligned stack are left untouched.
# $ra is never modified, so the caller return path is intact.
# ------------------------------------------------------------------
probe:
        li      $v0, 0                  # count = 0
        li      $t0, 0                  # i = 0
        slti    $t1, $a1, 2             # t1 = 1 when length < 2 (no pairs)
        bne     $t1, $zero, p_ret       # length 0 or 1 -> answer is 0
        nop                             # explicit delay-slot nop

p_loop:
        sll     $t2, $t0, 2             # byte offset = i * 4
        add     $t3, $a0, $t2           # t3 = address of a[i]
        lw      $t4, 0($t3)             # t4 = a[i]
        lw      $t5, 4($t3)             # t5 = a[i+1]
        slt     $t6, $t4, $t5           # t6 = 1 if a[i] < a[i+1] (signed)
        add     $v0, $v0, $t6           # count += rise
        addi    $t0, $t0, 1             # ++i
        bne     $t0, $a1, p_loop        # while i != n
        nop                             # explicit delay-slot nop

p_ret:
        jr      $ra                     # return to caller
        nop                             # explicit delay-slot nop