probe:
# Count distinct signed words in arr[0..n-1].
#   in : $a0 = base address, $a1 = n (0..16)
#   out: $v0 = number of distinct values (low 32 bits)
# Clobbers only caller-saved $t0-$t7; $s0-$s7, $fp, $gp, $ra,
# $a0, $a1 and the 8-byte-aligned stack are left untouched.

    move  $v0, $zero            # distinct counter = 0
    move  $t0, $zero            # i = 0 (outer index)
    beq   $a1, $t0, p_ret       # n == 0 -> answer is 0
    nop

p_outer:
    sll   $t1, $t0, 2           # byte offset = i * 4
    add   $t2, $a0, $t1
    lw    $t3, 0($t2)           # x = arr[i]
    move  $t4, $zero            # j = 0 (inner index)

p_inner:
    sll   $t5, $t4, 2           # byte offset = j * 4
    add   $t6, $a0, $t5
    lw    $t7, 0($t6)           # arr[j]
    beq   $t7, $t3, p_seen      # exact match -> x already counted
    nop
    addi  $t4, $t4, 1
    blt   $t4, $t0, p_inner     # while j < i
    nop
    addi  $v0, $v0, 1           # x absent from arr[0..i-1] -> new value

p_seen:
    addi  $t0, $t0, 1
    blt   $t0, $a1, p_outer     # while i < n
    nop

p_ret:
    jr    $ra                   # no frame was created, nothing to restore
    nop