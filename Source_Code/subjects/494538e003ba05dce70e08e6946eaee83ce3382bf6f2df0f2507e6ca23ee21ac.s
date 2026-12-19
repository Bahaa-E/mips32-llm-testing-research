probe:
# =====================================================================
# probe -- count the number of distinct values in a read-only word array
#
#   in : $a0 = base address of the word array (never written)
#        $a1 = element count, 0 <= $a1 <= 16
#   out: $v0 = number of distinct values (low 32 result bits)
#
#   clobbers only caller-saved temporaries: $v0, $t0-$t6
#   preserves: $s0-$s7, $fp, $gp, $ra, and the 8-byte-aligned stack
#             (no stack traffic at all, so alignment is untouched)
#
#   algorithm: O(n^2) scan, n <= 16, so a[i] is counted once, at its
#   first occurrence, by comparing it against every earlier element.
# =====================================================================

        li      $v0, 0                 # $v0 = running count of distinct values
        move    $t0, $a0               # $t0 = &a[i]  (walking pointer)
        move    $t1, $zero             # $t1 = i
        beq     $a1, $zero, p_ret      # length 0 -> 0 distinct values
        nop                            # explicit delay-slot filler

# ---------------- outer loop: one pass per element -------------------
p_outer:
        lw      $t2, 0($t0)            # $t2 = a[i]   (candidate value)
        move    $t3, $zero             # $t3 = j = 0
        move    $t4, $t1               # $t4 = i      (exclusive bound for j)

# ---------------- inner loop: search a[0 .. i-1] ---------------------
p_inner:
        sll     $t5, $t3, 2            # $t5 = j * 4  (byte offset)
        add     $t6, $a0, $t5          # $t6 = &a[j]
        lw      $t6, 0($t6)            # $t6 = a[j]
        beq     $t6, $t2, p_dup        # a[j] == a[i] -> already counted
        nop                            # explicit delay-slot filler
        addi    $t3, $t3, 1            # ++j
        blt     $t3, $t4, p_inner      # while j < i
        nop                            # explicit delay-slot filler
        addi    $v0, $v0, 1            # no earlier equal -> a[i] is new
        j       p_next
        nop                            # explicit delay-slot filler

p_dup:
        # a[i] duplicates an earlier element: contribute nothing

# ---------------- advance to the next element ------------------------
p_next:
        addi    $t1, $t1, 1            # ++i
        addi    $t0, $t0, 4            # $t0 = &a[i+1]
        blt     $t1, $a1, p_outer      # while i < length
        nop                            # explicit delay-slot filler

# ---------------- normal return path ---------------------------------
p_ret:
        jr      $ra                    # hand control back to the caller
        nop                            # explicit delay-slot filler