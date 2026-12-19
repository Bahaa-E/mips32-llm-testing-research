probe:
# ------------------------------------------------------------------
# Signed median of three 32-bit words.
#   in :  $a0, $a1, $a2   (32-bit words, signed compare)
#   out:  $v0             (low 32 result bits)
#
# Identity used:  median = a + b + c - max - min
# All work is add/sub, so the low 32 bits are exact even when the
# intermediate sum wraps around (two's complement, mod 2^32).
#
# Clobbers only caller-saved $v0, $t0, $t1, $t2.
# $s0-$s7, $fp, $gp are never written.
# $sp is never written, so the 8-byte-aligned stack is left intact.
# Return path: plain jr $ra with a filled delay slot.
# ------------------------------------------------------------------

    move    $v0, $a0                  # v0 = running sum
    addu    $v0, $v0, $a1
    addu    $v0, $v0, $a2

    move    $t0, $a0                  # t0 = running maximum
    move    $t1, $a0                  # t1 = running minimum

# ---- maximum: fold in $a1 ----
    slt     $t2, $t0, $a1             # t2 = 1 if a1 > max
    beq     $t2, $zero, p_max_1
     nop                              # explicit delay-slot nop
    move    $t0, $a1
p_max_1:
# ---- maximum: fold in $a2 ----
    slt     $t2, $t0, $a2             # t2 = 1 if a2 > max
    beq     $t2, $zero, p_max_2
     nop                              # explicit delay-slot nop
    move    $t0, $a2
p_max_2:

# ---- minimum: fold in $a1 ----
    slt     $t2, $a1, $t1             # t2 = 1 if a1 < min
    beq     $t2, $zero, p_min_1
     nop                              # explicit delay-slot nop
    move    $t1, $a1
p_min_1:
# ---- minimum: fold in $a2 ----
    slt     $t2, $a2, $t1             # t2 = 1 if a2 < min
    beq     $t2, $zero, p_min_2
     nop                              # explicit delay-slot nop
    move    $t1, $a2
p_min_2:

# ---- median = sum - max - min ----
    subu    $v0, $v0, $t0
    subu    $v0, $v0, $t1

    jr      $ra                       # caller return path
     nop                              # explicit delay-slot nop