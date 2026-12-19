# ------------------------------------------------------------------
# probe : smallest k with 2^k >= x      (1 <= x <= 2147483647)
#   in  : $a0 = x   (32-bit word)
#   out : $v0 = k   (low 32 result bits, 0 <= k <= 31)
#   clobbers : $t0-$t1 only (caller-saved), so $s0-$s7, $fp, $gp
#              are never written and stay intact.
#   stack : 8-byte frame holding $ra, removed before return, so the
#           8-byte-aligned $sp and the caller return path are restored.
#
#   Idea: let v = x - 1 (v >= 0 since x >= 1).  The number of logical
#   right shifts needed to turn v into zero is exactly the smallest
#   k with 2^k >= x  (v = 0, i.e. x = 1, gives k = 0).
# ------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -8          # 8-byte frame, keeps $sp aligned
        sw      $ra, 4($sp)           # save caller return path

        addu    $t0, $zero, $zero     # $t0 = k = 0
        addiu   $t1, $a0, -1          # $t1 = v = x - 1

p_probe_loop:                         # count shifts until v == 0
        beq     $t1, $zero, p_probe_done
        nop                           # filled delay slot
        srli    $t1, $t1, 1           # v >>= 1
        addiu   $t0, $t0, 1           # k++
        j       p_probe_loop
        nop                           # filled delay slot

p_probe_done:
        addu    $v0, $t0, $zero       # return low 32 bits of k

        lw      $ra, 4($sp)           # restore return address
        addiu   $sp, $sp, 8           # restore 8-byte-aligned stack
        jr      $ra
        nop                           # filled delay slot