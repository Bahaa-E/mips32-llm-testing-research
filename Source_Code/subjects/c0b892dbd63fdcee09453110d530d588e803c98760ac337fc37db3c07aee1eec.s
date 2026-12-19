probe:
    li   $t1, 0x55555555
    move $t0, $a0
    srli $t0, $t0, 1
    and  $t0, $t0, $t1
    sub  $t2, $a0, $t0          # x = x - ((x>>1) & 0x55555555)
    li   $t1, 0x33333333
    and  $a0, $t2, $t1
    srli $t0, $t2, 2
    and  $t0, $t0, $t1
    add  $t2, $a0, $t0          # x = (x & 0x33333333) + ((x>>2) & 0x33333333)
    srli $t0, $t2, 4
    add  $t2, $t2, $t0
    li   $t1, 0x0F0F0F0F
    and  $t2, $t2, $t1          # x = (x + (x>>4)) & 0x0F0F0F0F
    srli $t0, $t2, 8
    add  $t2, $t2, $t0
    srli $t0, $t2, 16
    add  $t2, $t2, $t0          # fold byte sums into low byte
    andi $v0, $t2, 0x3F         # low 6 bits hold the count (0..32)
    jr   $ra
    nop