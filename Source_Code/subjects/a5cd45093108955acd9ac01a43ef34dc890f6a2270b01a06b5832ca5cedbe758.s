probe:
# ------------------------------------------------------------------
# probe : trailing zero-bit count (ctz) of one 32-bit word
#   in    : $a0 = argument word
#   out   : $v0 = number of least-significant zero bits, 32 if $a0 == 0
#   uses  : $v0, $t0, $t1  (caller-saved scratch only)
#   keeps : $sp (never moved, stays 8-byte aligned), $ra,
#           $s0-$s7, $fp, $gp  (never written)
# ------------------------------------------------------------------
        li      $v0, 32                 # default: all-zero word yields 32
        move    $t0, $a0                # $t0 = working copy of the argument
        beq     $t0, $zero, p_probe_ret # zero word -> result already 32
        nop                             # explicit filler after control transfer

        li      $v0, 0                  # zero-bit accumulator

p_probe_loop:
        andi    $t1, $t0, 1             # isolate the current lowest bit
        bne     $t1, $zero, p_probe_ret # first 1-bit found -> done
        nop                             # explicit filler after control transfer

        srl     $t0, $t0, 1             # logical shift: next bit becomes lowest
        addiu   $v0, $v0, 1             # count one more trailing zero
        b       p_probe_loop            # scan upward
        nop                             # explicit filler after control transfer

p_probe_ret:
        jr      $ra                     # normal return path, $ra unmodified
        nop                             # explicit filler after control transfer