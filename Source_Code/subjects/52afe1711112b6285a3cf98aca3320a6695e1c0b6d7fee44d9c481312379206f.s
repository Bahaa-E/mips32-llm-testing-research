# probe: longest run of adjacent equal values in a read-only word array
#   in : $a0 = base address, $a1 = length (0..16)
#   out: $v0 = length of longest run (0 if array empty)
#   uses only caller-saved $t0-$t5 and $v0; $sp, $ra, $s0-$s7, $fp, $gp untouched

probe:
    li      $v0, 0                  # default result for empty array
    blez    $a1, p_ret              # length 0 -> nothing to scan
    nop

    move    $t0, $a0                # $t0 = cursor over the array
    move    $t1, $a1                # $t1 = elements still to consume
    lw      $t2, 0($t0)             # $t2 = value of current run
    li      $t3, 1                  # $t3 = current run length
    li      $v0, 1                  # best run so far

p_loop:
    addi    $t1, $t1, -1            # consume one element
    blez    $t1, p_ret              # array exhausted
    nop

    addi    $t0, $t0, 4             # advance to next word
    lw      $t4, 0($t0)             # fetch next value
    bne     $t4, $t2, p_reset       # value changed -> new run starts
    nop

    addi    $t3, $t3, 1             # run continues, grow it
    slt     $t5, $v0, $t3           # $t5 = 1 if current run beats best
    beq     $t5, $zero, p_loop      # no improvement, keep scanning
    nop
    move    $v0, $t3                # record new best run length
    b       p_loop
    nop

p_reset:
    move    $t2, $t4                # adopt new value
    li      $t3, 1                  # run restarts at length one
    b       p_loop
    nop

p_ret:
    jr      $ra                     # return to caller, stack untouched
    nop