# ---------------------------------------------------------------
# probe: population count (number of set bits) of a 32-bit word
#   in :  $a0 = 32-bit argument
#   out:  $v0 = low 32 bits of the popcount
#   clobbers only caller-saved $t0-$t2
#   preserves $s0-$s7, $fp, $gp, stack pointer and return address
#   straight-line SWAR code: no branches, no I/O, no data section
# ---------------------------------------------------------------
probe:
    # ---- stage 1: fold pairs of adjacent bits (2-bit sums) ----
    andi    $t0, $a0, 0x5555          # $t0 = x & 0x55555555 (even bits)
    srli    $t1, $a0, 1               # $t1 = x >> 1
    and     $t1, $t1, $t0             # keep bits that had a neighbour
    subu    $t0, $t0, $t1             # each 2-bit field now holds 0..2

    # ---- stage 2: fold nibbles (4-bit sums, max 4) ----
    andi    $t1, $t0, 0x3333          # low half of each 4-bit field
    srli    $t2, $t0, 2
    andi    $t2, $t2, 0x3333          # high half of each 4-bit field
    addu    $t0, $t1, $t2             # each nibble holds 0..4

    # ---- stage 3: fold bytes (8-bit sums, max 8) ----
    andi    $t1, $t0, 0x0f0f          # low nibble of each byte
    srli    $t2, $t0, 4
    and     $t2, $t2, $t1             # high nibble of each byte
    addu    $t0, $t1, $t2             # each byte holds 0..8, no carry out

    # ---- stage 4: horizontal add of the four bytes ----
    srli    $t1, $t0, 8
    addu    $t0, $t0, $t1             # bytes 0+1 and 2+3 (max 16)
    srli    $t1, $t0, 16
    addu    $v0, $t0, $t1             # low 16 bits hold the total (max 32)

    andi    $v0, $v0, 0x3f            # normalise result to 0..32
    jr      $ra                       # return to caller
    nop                               # explicit delay-slot filler