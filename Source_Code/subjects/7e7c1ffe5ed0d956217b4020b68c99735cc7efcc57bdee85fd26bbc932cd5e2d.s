# ------------------------------------------------------------------
# probe : signed nondecreasing test for a read-only word array
#
#   in :  $a0 = base address of the word array (read-only)
#         $a1 = element count, 0 .. 16
#   out:  $v0 = 1  if a[0] <= a[1] <= ... <= a[n-1]  (signed compare)
#         $v0 = 0  otherwise
#
#   Clobbers only caller-saved registers ($t0-$t4).
#   $s0-$s7, $fp, $gp, $ra and $sp are never modified, so the
#   8-byte-aligned stack and the caller return path are intact.
#   No syscalls, no I/O, no static data, no coprocessor use.
# ------------------------------------------------------------------
probe:
    li      $v0, 1                    # optimistic answer: sorted
    blez    $a1, p_probe_ret          # n == 0 -> trivially nondecreasing
    nop                               # explicit delay-slot filler

    move    $t0, $a0                  # $t0 = cursor over the array
    lw      $t1, 0($t0)               # $t1 = previous element (a[0])
    addiu   $t0, $t0, 4               # cursor -> a[1]
    addiu   $t2, $a1, -1              # $t2 = comparisons left (n-1 >= 0)

p_probe_loop:
    blez    $t2, p_probe_ret          # all pairs checked, answer stays 1
    nop

    lw      $t3, 0($t0)               # $t3 = current element
    addiu   $t0, $t0, 4               # advance cursor
    addiu   $t2, $t2, -1              # one pair fewer to check

    slt     $t4, $t3, $t1             # $t4 = 1 when current < previous
    beq     $t4, $zero, p_probe_loop  # order still OK -> next pair
    nop

    li      $v0, 0                    # violation found -> result 0

p_probe_ret:
    jr      $ra                       # back to caller, $sp untouched
    nop