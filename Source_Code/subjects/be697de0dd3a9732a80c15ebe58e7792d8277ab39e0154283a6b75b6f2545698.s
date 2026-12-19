probe:
# ------------------------------------------------------------------
# Signed median of three 32-bit words.
#   in :  $a0, $a1, $a2      out:  $v0  (low 32 result bits)
#
# Only caller-saved temporaries $t0-$t4 are touched, so $s0-$s7,
# $fp, $gp, $ra and $sp are left exactly as found: the 8-byte
# aligned stack and the caller return path are restored implicitly.
#
# Sorting network (3 comparators):
#   sort (x,y) ; if (y>z) swap(y,z) and re-sort (x,y) ; y is median.
# ------------------------------------------------------------------

    move    $t0, $a0              # x = a0
    move    $t1, $a1              # y = a1
    move    $t2, $a2              # z = a2

# --- comparator 1: make x <= y -------------------------------------
    slt     $t3, $t1, $t0         # $t3 = (y < x) ?  signed compare
    beq     $t3, $zero, p_pair1_done
    nop                           # explicit delay-slot filler
    move    $t4, $t0              # swap x and y
    move    $t0, $t1
    move    $t1, $t4
p_pair1_done:

# --- comparator 2: if y <= z then y is already the median ----------
    slt     $t3, $t2, $t1         # $t3 = (z < y) ?  signed compare
    beq     $t3, $zero, p_median
    nop                           # explicit delay-slot filler
    move    $t4, $t1              # swap y and z
    move    $t1, $t2
    move    $t2, $t4

# --- comparator 3: the swap may have broken x <= y, fix it ---------
    slt     $t3, $t1, $t0         # $t3 = (y < x) ?  signed compare
    beq     $t3, $zero, p_median
    nop                           # explicit delay-slot filler
    move    $t4, $t0              # swap x and y
    move    $t0, $t1
    move    $t1, $t4

p_median:
    move    $v0, $t1              # median -> $v0
    jr      $ra                   # back to caller
    nop                           # explicit delay-slot filler