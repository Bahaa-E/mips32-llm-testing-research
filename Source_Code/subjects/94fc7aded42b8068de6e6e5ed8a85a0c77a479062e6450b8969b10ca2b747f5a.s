# ------------------------------------------------------------------
# probe: maximum sum over contiguous subarrays (empty subarray allowed)
#   in : $a0 = base address of word array (read-only), $a1 = length (0..16)
#   out: $v0 = low 32 bits of the maximum sum (>= 0, since empty allowed)
#   clobbers: $v0, $v1, $t0, $t1, $t2, $t3  (all caller-saved)
#   preserves: $s0-$s7, $fp, $gp, $ra, $sp (stack untouched, stays 8-byte aligned)
#   algorithm: Kadane with restart-at-zero (cur = max(0, cur + x))
# ------------------------------------------------------------------
probe:
    li    $v0, 0                  # best = 0  (empty subarray counts)
    li    $v1, 0                  # cur  = 0
    li    $t0, 0                  # i = 0
    beq   $a1, $zero, p_probe_ret # length 0 -> answer 0
    nop

p_probe_loop:
    sll   $t1, $t0, 2             # byte offset = i * 4
    add   $t2, $a0, $t1           # address of a[i]
    lw    $t3, 0($t2)             # x = a[i]   (signed, -1000..1000)
    add   $v1, $v1, $t3           # cur = cur + x
    bgez  $v1, p_probe_pos        # cur >= 0 ? keep prefix
    nop
    move  $v1, $zero              # cur < 0 : drop the prefix, restart at 0
    j     p_probe_next
    nop

p_probe_pos:
    ble   $v0, $v1, p_probe_take  # cur >= best ?
    nop
    j     p_probe_next
    nop

p_probe_take:
    move  $v0, $v1                # best = cur

p_probe_next:
    addi  $t0, $t0, 1             # ++i
    blt   $t0, $a1, p_probe_loop  # while (i < n)
    nop

p_probe_ret:
    jr    $ra                     # return; $sp and $ra unchanged
    nop