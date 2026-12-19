probe:
# ------------------------------------------------------------------
# probe : count the number of DISTINCT signed 32-bit words in the
#         read-only array a[0 .. $a1-1] whose base is in $a0.
#         $a1 is 0..16, so an O(n^2) scan (<= 120 compares) is used.
#         Result (low 32 bits) is returned in $v0.
#
# Register policy:
#   * only caller-saved temporaries are used: $v0, $t0-$t7
#   * $s0-$s7, $fp, $gp are never written  -> preserved
#   * $a0, $a1 are never written           -> arguments intact
#   * $sp is never modified                -> stays 8-byte aligned
#   * no jal / no helper calls             -> $ra untouched
#   * every control transfer is followed by an explicit nop
# ------------------------------------------------------------------

    li      $v0, 0                    # count = 0
    blez    $a1, p_probe_ret          # n <= 0  ->  0 distinct values
    nop

    li      $t0, 0                    # i = 0
    move    $t6, $a0                  # t6 = base address of the array

p_probe_outer:
    sll     $t7, $t0, 2               # t7 = i * 4  (byte offset)
    add     $t1, $t6, $t7
    lw      $t1, 0($t1)               # t1 = x = a[i]
    li      $t2, 0                    # j = 0

p_probe_inner:                        # search a[0 .. i-1] for x
    sll     $t3, $t2, 2               # t3 = j * 4
    add     $t4, $t6, $t3
    lw      $t5, 0($t4)               # t5 = a[j]
    beq     $t5, $t1, p_probe_next    # x already seen -> not new
    nop
    addiu   $t2, $t2, 1               # j++
    blt     $t2, $t0, p_probe_inner   # while j < i
    nop
    addiu   $v0, $v0, 1               # x is new: count++

p_probe_next:
    addiu   $t0, $t0, 1               # i++
    blt     $t0, $a1, p_probe_outer   # while i < n
    nop

p_probe_ret:
    jr      $ra                       # return to caller
    nop