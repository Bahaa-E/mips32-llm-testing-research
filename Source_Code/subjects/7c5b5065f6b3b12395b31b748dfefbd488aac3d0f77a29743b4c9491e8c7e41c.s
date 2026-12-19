# ------------------------------------------------------------------
# probe : count the number of distinct values in a word array
#
#   in :  $a0 = base address of the word array (read only)
#         $a1 = element count, 0 .. 16
#   out:  $v0 = low 32 bits of the number of distinct values
#
#   Clobbers only caller-saved temporaries ($t0-$t5).
#   $sp, $ra, $fp, $gp, $s0-$s7 are never written, so the
#   8-byte-aligned stack and the caller return path are intact.
#   No stack frame is needed: the scan is done in registers.
# ------------------------------------------------------------------
probe:
    li      $v0, 0                  # distinct = 0
    blez    $a1, p_probe_ret        # length 0 (or bad) -> result 0
    nop

    move    $t0, $a0                # $t0 -> a[i]
    li      $t1, 0                  # $t1 = i

p_probe_outer:
    lw      $t2, 0($t0)             # $t2 = a[i]
    move    $t3, $a0                # $t3 -> a[j]
    li      $t4, 0                  # $t4 = j

p_probe_inner:                      # compare a[i] with a[0..i-1]
    lw      $t5, 0($t3)             # $t5 = a[j]
    beq     $t5, $t2, p_probe_skip  # already counted -> not distinct
    nop
    addiu   $t3, $t3, 4             # advance inner pointer
    addiu   $t4, $t4, 1             # j++
    blt     $t4, $t1, p_probe_inner # while j < i
    nop

    addiu   $v0, $v0, 1             # first occurrence -> distinct++

p_probe_skip:
    addiu   $t0, $t0, 4             # advance outer pointer
    addiu   $t1, $t1, 1             # i++
    blt     $t1, $a1, p_probe_outer # while i < length
    nop

p_probe_ret:
    jr      $ra                     # return to caller
    nop