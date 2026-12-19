probe:
# ---------------------------------------------------------------
# $a0 = base address of read-only word array
# $a1 = length (0..16)
# returns $v0 = max{ a[i] - a[j] : 0 <= i < j < n }
#               = 0 if no pair exists or every difference is < 0
#
# Only caller-saved temporaries ($t0-$t9, $v0, $v1) are used.
# $ra, $sp, $s0-$s7, $fp and $gp are never modified, so the
# 8-byte-aligned stack and the caller return path are intact.
# ---------------------------------------------------------------

    li      $v0, 0                 # best = 0  (clamp: never negative)
    slti    $t0, $a1, 2            # length < 2  ->  no pair possible
    bne     $t0, $zero, p_ret
    nop

    li      $t1, 0                 # i = 0

p_outer:
    addiu   $t2, $a1, -1           # n - 1
    slt     $t3, $t1, $t2          # i < n-1 ?
    beq     $t3, $zero, p_ret      # no more valid i
    nop

    addi    $t4, $t1, 1            # j = i + 1

p_inner:
    sll     $t5, $t1, 2            # i * 4
    add     $t6, $a0, $t5
    lw      $t7, 0($t6)            # a[i]

    sll     $t8, $t4, 2            # j * 4
    add     $t9, $a0, $t8
    lw      $v1, 0($t9)            # a[j]

    sub     $v1, $t7, $v1          # d = a[i] - a[j]

    slt     $t0, $v0, $v1          # best < d ?
    beq     $t0, $zero, p_next
    nop
    move    $v0, $v1               # best = d

p_next:
    addi    $t4, $t4, 1            # ++j
    slt     $t0, $t4, $a1          # j < n ?
    bne     $t0, $zero, p_inner
    nop

    addi    $t1, $t1, 1            # ++i
    j       p_outer
    nop

p_ret:
    jr      $ra
    nop