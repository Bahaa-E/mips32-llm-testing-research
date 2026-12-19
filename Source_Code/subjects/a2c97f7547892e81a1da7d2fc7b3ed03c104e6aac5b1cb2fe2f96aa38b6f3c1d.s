probe:
# ------------------------------------------------------------------
# probe : count the number of distinct values in a word array
#
#   in   : $a0 = base address of the (read-only) word array
#          $a1 = element count, 0 <= $a1 <= 16
#   out  : $v0 = number of distinct values (low 32 result bits)
#
#   clobbers only caller-saved $t0-$t8
#   $s0-$s7, $fp, $gp, $ra and $sp are never written, so the
#   8-byte-aligned stack and the caller return path are intact.
#   No stack frame is needed: n <= 16 makes the O(n^2) scan cheap.
# ------------------------------------------------------------------
    move  $v0, $zero              # distinct := 0
    beq   $a1, $zero, p_probe_ret
    nop                           # empty array -> answer 0

    move  $t0, $zero              # i := 0

p_probe_outer:
    sll   $t1, $t0, 2             # byte offset of a[i]
    add   $t2, $a0, $t1
    lw    $t3, 0($t2)             # x := a[i]

    move  $t4, $zero              # j := 0

p_probe_inner:
    bge   $t4, $t0, p_probe_new   # j == i : every earlier slot checked
    nop
    sll   $t6, $t4, 2             # byte offset of a[j]
    add   $t7, $a0, $t6
    lw    $t8, 0($t7)             # y := a[j]
    beq   $t8, $t3, p_probe_next  # y == x : a[i] already counted
    nop
    addi  $t4, $t4, 1             # j := j + 1
    j     p_probe_inner
    nop

p_probe_new:
    addi  $v0, $v0, 1             # a[i] is new -> distinct := distinct + 1

p_probe_next:
    addi  $t0, $t0, 1             # i := i + 1
    blt   $t0, $a1, p_probe_outer
    nop

p_probe_ret:
    jr    $ra                     # back to the caller
    nop