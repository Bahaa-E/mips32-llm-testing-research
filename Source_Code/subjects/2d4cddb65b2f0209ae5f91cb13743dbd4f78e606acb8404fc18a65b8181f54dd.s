probe:
# ---------------------------------------------------------------------
# probe(base in $a0, length in $a1) -> $v0
#   $v0 = 1  if a[0] <= a[1] <= ... <= a[n-1]  (signed, nondecreasing)
#   $v0 = 0  otherwise
#   n == 0 (or n <= 0) is vacuously nondecreasing -> 1
#
# Clobbers only caller-saved $t0-$t3 (plus $v0 result).
# $s0-$s7, $fp, $gp, $ra and $sp are never written, so the 8-byte
# aligned stack and the caller return path are left exactly as found.
# ---------------------------------------------------------------------
        li      $v0, 1                  # assume nondecreasing
        blez    $a1, p_probe_ret        # n <= 0 : nothing to compare
        nop
        move    $t0, $zero              # i = 0
        lw      $t1, 0($a0)             # prev = a[0]   (n >= 1 here)
p_probe_loop:
        addi    $t0, $t0, 1             # ++i
        beq     $t0, $a1, p_probe_ret   # i == n : scan complete
        nop
        sll     $t2, $t0, 2             # byte offset = 4*i
        add     $t2, $a0, $t2
        lw      $t3, 0($t2)             # cur = a[i]
        blt     $t3, $t1, p_probe_bad   # cur < prev : violation found
        nop
        move    $t1, $t3                # prev = cur
        b       p_probe_loop
        nop
p_probe_bad:
        li      $v0, 0                  # not nondecreasing
p_probe_ret:
        jr      $ra                     # return to caller
        nop