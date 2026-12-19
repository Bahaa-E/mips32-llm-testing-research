# ---------------------------------------------------------------------------
# probe: count the number of distinct values in a read-only word array
#
#   in :  $a0 = base address of the word array (read-only, may be 0 if len=0)
#         $a1 = element count, 0 .. 16
#   out:  $v0 = number of distinct values (low 32 bits)
#
#   Clobbers only caller-saved temporaries ($t0-$t6) and $v0.
#   $ra is only read, never written.  $sp is never modified, so the
#   8-byte-aligned stack and the caller return path are left intact.
#   $s0-$s7, $fp and $gp are never touched.
#
#   Algorithm: O(n^2) linear scan, n <= 16, so at most 120 comparisons.
#   Element i is counted only when it differs from every a[0..i-1].
#   Equality is a plain 32-bit word compare, so the full signed range
#   -2147483648 .. 2147483647 is handled correctly.
# ---------------------------------------------------------------------------
probe:
    li      $v0, 0                  # count = 0
    blez    $a1, p_probe_ret        # length 0 (or bad) -> 0 distinct
    nop

    move    $t0, $a0                # p = &a[i]
    move    $t1, $a1                # n = length
    li      $t2, 0                  # i = 0

p_probe_outer:
    lw      $t3, 0($t0)             # x = a[i]
    li      $t4, 0                  # j = 0
    move    $t5, $a0                # q = &a[0]

p_probe_scan:                       # compare x against a[j], j = 0 .. i-1
    lw      $t6, 0($t5)             # y = a[j]
    beq     $t6, $t3, p_probe_step  # x already seen earlier -> not distinct
    nop
    addiu   $t5, $t5, 4             # q += 4
    addiu   $t4, $t4, 1             # j += 1
    bne     $t4, $t2, p_probe_scan  # keep scanning while j != i
    nop
    addiu   $v0, $v0, 1             # x matched nothing -> new distinct value

p_probe_step:
    addiu   $t0, $t0, 4             # p += 4
    addiu   $t2, $t2, 1             # i += 1
    bne     $t2, $t1, p_probe_outer # continue while i != n
    nop

p_probe_ret:
    jr      $ra                     # return with result in $v0
    nop