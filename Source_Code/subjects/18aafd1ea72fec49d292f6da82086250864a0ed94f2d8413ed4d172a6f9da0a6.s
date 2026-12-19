# ------------------------------------------------------------------
# probe : smallest k with 2^k >= x      (1 <= x <= 0x7FFFFFFF)
#   in : $a0 = x            out : $v0 = k   (0 <= k <= 31)
#   clobbers only caller-saved $t0/$t1
#   $sp (8-byte aligned), $ra, $s0-$s7, $fp, $gp are left untouched
# ------------------------------------------------------------------
probe:
        li      $v0, 0                # k = 0
        li      $t0, 1                # $t0 = 2^k  (unsigned view)

p_probe_loop:
        sltu    $t1, $t0, $a0         # $t1 = (2^k < x) ? 1 : 0   unsigned
        beq     $t1, $zero, p_probe_done
        nop                           # branch delay slot

        sll     $t0, $t0, 1           # 2^(k+1); loop exits at 0x80000000
        addiu   $v0, $v0, 1           # k = k + 1
        j       p_probe_loop
        nop                           # jump delay slot

p_probe_done:
        jr      $ra                   # return, $v0 = k
        nop                           # jump delay slot