probe:
# ---------------------------------------------------------------
# probe($a0 = word* base, $a1 = length 0..16)
#   -> $v0 = length of longest contiguous strictly increasing run
#   -> empty array yields 0
# Uses only caller-saved temporaries ($t0-$t6), so $s0-$s7, $fp,
# $gp and $sp are never modified; return is a plain jr $ra.
# ---------------------------------------------------------------
    li      $v0, 0                  # default answer (empty input)
    beq     $a1, $zero, p_ret       # length == 0 -> return 0
    nop

    lw      $t2, 0($a0)             # prev = a[0]
    li      $t3, 1                  # cur  = 1  (run of one element)
    li      $t1, 1                  # best = 1  (n >= 1 here)
    li      $t0, 1                  # i    = 1

p_loop:
    beq     $t0, $a1, p_end         # i == n -> scan finished
    nop

    sll     $t4, $t0, 2             # byte offset = i * 4
    addu    $t4, $a0, $t4
    lw      $t5, 0($t4)             # cur value (signed word)

    slt     $t6, $t2, $t5           # prev < cur ?  (signed compare)
    beq     $t6, $zero, p_reset     # not strictly increasing -> restart
    nop
    addiu   $t3, $t3, 1             # extend the current run
    j       p_best
    nop

p_reset:
    li      $t3, 1                  # new run starts at this element

p_best:
    move    $t2, $t5                # prev = cur value
    slt     $t6, $t1, $t3           # best < cur ?
    beq     $t6, $zero, p_next
    nop
    move    $t1, $t3                # best = cur

p_next:
    addiu   $t0, $t0, 1             # i++
    j       p_loop
    nop

p_end:
    move    $v0, $t1                # result = longest run length

p_ret:
    jr      $ra                     # caller return path
    nop