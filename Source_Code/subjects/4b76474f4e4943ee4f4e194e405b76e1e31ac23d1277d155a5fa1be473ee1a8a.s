probe:
# ------------------------------------------------------------------
# $a0 = base address of read-only word array a[0..$a1-1]
# $a1 = length (0..16), elements signed -1000..1000
# returns $v0 = max(0, max over i<j of (a[i]-a[j]))
#
# Strategy: single pass.  $t1 holds max(a[0..j-1]); for each j>=1 the
# candidate a[i]-a[j] is largest when a[i] is that prefix maximum.
# $v0 starts at 0, so "no pair" and "all differences negative" both
# yield 0 automatically.
#
# Clobbers only caller-saved $t0-$t5.  $s0-$s7, $fp, $gp, $ra and $sp
# are untouched, so the 8-byte-aligned stack and the caller return
# path are preserved.
# ------------------------------------------------------------------
    li      $v0, 0               # best = 0
    slti    $t0, $a1, 2          # length < 2 ?
    bne     $t0, $zero, p_ret    # yes -> no pair, return 0
    nop
    lw      $t1, 0($a0)          # $t1 = running max = a[0]
    li      $t2, 1               # $t2 = j = 1

p_loop:
    sll     $t3, $t2, 2          # byte offset = 4*j
    add     $t3, $a0, $t3
    lw      $t3, 0($t3)          # $t3 = a[j]
    sub     $t4, $t1, $t3        # candidate = prefix_max - a[j]
    slt     $t5, $t4, $v0        # candidate < best ?
    beq     $t5, $zero, p_upd    # no -> candidate wins
    nop
    j       p_max
    nop
p_upd:
    move    $v0, $t4             # best = candidate
p_max:
    slt     $t5, $t1, $t3        # a[j] > prefix_max ?
    beq     $t5, $zero, p_next   # no -> keep prefix_max
    nop
    move    $t1, $t3             # prefix_max = a[j]
p_next:
    addi    $t2, $t2, 1          # ++j
    slt     $t5, $t2, $a1        # j < length ?
    bne     $t5, $zero, p_loop   # yes -> next element
    nop
p_ret:
    jr      $ra                  # return low 32 bits in $v0
    nop