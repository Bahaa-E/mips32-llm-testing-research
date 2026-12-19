# ---------------------------------------------------------------
# probe:  $a0 = base address of word array (read only)
#         $a1 = length (0..16)
#         returns in $v0 : max over i<j of (a[i]-a[j]), or 0 if
#                          every difference is negative / no pair
#
# Method: scan j = 1..n-1 keeping min(a[0..j-1]) in $t1.
#         For each j the best difference ending at j is
#         a[j] - min, so only that candidate must be tested.
#         $v0 starts at 0 and is only raised, so an all-negative
#         array (or n < 2) naturally yields 0.
#
# Clobbers only caller-saved $t0-$t6 and $v0.
# $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned stack are untouched.
# ---------------------------------------------------------------
probe:
        li      $v0, 0                  # result = 0 (floor)
        slti    $t5, $a1, 2             # length < 2 ?
        bne     $t5, $zero, p_probe_ret # no pair possible
        nop
        move    $t0, $a0                # $t0 = &a[j]
        sll     $t5, $a1, 2             # byte size of array
        add     $t6, $a0, $t5           # $t6 = one-past-end pointer
        lw      $t1, 0($t0)             # $t1 = min so far = a[0]
        addi    $t0, $t0, 4             # advance to a[1]

p_probe_loop:
        lw      $t3, 0($t0)             # $t3 = a[j]
        sub     $t4, $t3, $t1           # $t4 = a[j] - min(a[0..j-1])
        sub     $t5, $t4, $v0           # candidate - current best
        blez    $t5, p_probe_next       # not an improvement
        nop
        move    $v0, $t4                # new best difference
p_probe_next:
        sub     $t5, $t3, $t1           # a[j] - min
        bgtz    $t5, p_probe_cont       # a[j] > min, keep min
        nop
        move    $t1, $t3                # new minimum
p_probe_cont:
        addi    $t0, $t0, 4             # next element
        bne     $t0, $t6, p_probe_loop  # while (&a[j] != end)
        nop
p_probe_ret:
        jr      $ra                     # return low 32 bits in $v0
        nop