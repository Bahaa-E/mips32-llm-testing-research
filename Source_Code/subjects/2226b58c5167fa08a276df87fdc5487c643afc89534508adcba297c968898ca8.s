probe:
# ------------------------------------------------------------------
# probe($a0 = const int *a, $a1 = n)  ->  $v0
#
# Counts the strict rises between adjacent elements, i.e. the number
# of indices i with 1 <= i <= n-1  and  a[i] > a[i-1]  (signed compare).
# n is in 0..16, so the answer is 0..15 and always fits in $v0.
#
# Only caller-saved temporaries ($t0-$t7) are used, therefore
# $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned stack are untouched.
# Every control transfer is followed by an explicit nop, so the code
# is correct whether or not the simulator executes branch delay slots.
# ------------------------------------------------------------------

    add   $v0, $zero, $zero      # count = 0
    slti  $t1, $a1, 2            # n < 2 ?  (n == 0 or n == 1 -> no pairs)
    bne   $t1, $zero, p_done     # nothing to compare, skip the loop
    nop                          # explicit delay-slot filler

    addi  $t0, $zero, 1          # i = 1

p_loop:
    sll   $t2, $t0, 2            # byte offset = 4*i
    add   $t3, $a0, $t2          # $t3 = &a[i]
    lw    $t4, -4($t3)           # $t4 = a[i-1]
    lw    $t5, 0($t3)            # $t5 = a[i]
    slt   $t6, $t4, $t5          # signed: a[i-1] < a[i] ?  -> 1 / 0
    add   $v0, $v0, $t6          # count += (strict rise)
    addi  $t0, $t0, 1            # ++i
    slt   $t7, $t0, $a1          # i < n ?
    bne   $t7, $zero, p_loop     # examine the next adjacent pair
    nop                          # explicit delay-slot filler

p_done:
    jr    $ra                    # return through the saved link register
    nop                          # explicit delay-slot filler