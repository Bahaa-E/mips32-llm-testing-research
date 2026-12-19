probe:
# ------------------------------------------------------------------
# probe : count the number of distinct values in a word array
#
#   in   : $a0 = base address of read-only word array
#          $a1 = length n, 0 <= n <= 16
#   out  : $v0 = low 32 bits of the number of distinct values
#
#   Clobbers only caller-saved registers plus $s0-$s3, which are
#   saved on entry and restored on exit.  $s4-$s7, $fp ($s8) and
#   $gp ($28) are never written.
#   Frame = 24 bytes (multiple of 8) so $sp keeps 8-byte alignment.
#   Comparison is by equality only, so signed element range is
#   irrelevant; no memory outside the input array is touched.
# ------------------------------------------------------------------
    addiu   $sp, $sp, -24
    sw      $ra,  0($sp)
    sw      $s0,  4($sp)
    sw      $s1,  8($sp)
    sw      $s2, 12($sp)
    sw      $s3, 16($sp)

    move    $s0, $a0           # $s0 = array base
    move    $s1, $a1           # $s1 = n
    li      $s2, 0             # $s2 = distinct count
    li      $s3, 0             # $s3 = index i

p_probe_outer:
    slt     $t0, $s3, $s1      # i < n ?
    beq     $t0, $zero, p_probe_done
    nop
    sll     $t0, $s3, 2        # byte offset of arr[i]
    add     $t0, $s0, $t0
    lw      $t1, 0($t0)        # $t1 = arr[i]
    move    $a0, $s0           # helper: base
    move    $a1, $s3           # helper: scan arr[0 .. i-1]
    move    $a2, $t1           # helper: value to look for
    jal     p_probe_contains
    nop
    beq     $v0, $zero, p_probe_new
    nop
p_probe_next:
    addiu   $s3, $s3, 1        # i++
    j       p_probe_outer
    nop
p_probe_new:
    addiu   $s2, $s2, 1        # first occurrence seen -> count++
    j       p_probe_next
    nop
p_probe_done:
    move    $v0, $s2           # result (low 32 bits)
    lw      $ra,  0($sp)
    lw      $s0,  4($sp)
    lw      $s1,  8($sp)
    lw      $s2, 12($sp)
    lw      $s3, 16($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop


# ------------------------------------------------------------------
# p_probe_contains (helper, caller-saved only)
#   in  : $a0 = base, $a1 = number of leading elements to scan,
#         $a2 = value
#   out : $v0 = 1 if value occurs in base[0 .. $a1-1], else 0
#   clobbers $t0-$t2 and $v0 (allowed for a helper)
# ------------------------------------------------------------------
p_probe_contains:
    li      $v0, 0
    li      $t0, 0
p_probe_c_loop:
    slt     $t1, $t0, $a1      # j < limit ?
    beq     $t1, $zero, p_probe_c_end
    nop
    sll     $t2, $t0, 2
    add     $t2, $a0, $t2
    lw      $t2, 0($t2)
    beq     $t2, $a2, p_probe_c_found
    nop
    addiu   $t0, $t0, 1
    j       p_probe_c_loop
    nop
p_probe_c_found:
    li      $v0, 1
p_probe_c_end:
    jr      $ra
    nop