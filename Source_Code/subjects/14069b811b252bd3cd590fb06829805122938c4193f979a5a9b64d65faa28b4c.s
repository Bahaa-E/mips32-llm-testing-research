probe:
# ------------------------------------------------------------------
# probe -- trailing zero-bit count (ctz) of one 32-bit word
#   in : $a0 = value
#   out: $v0 = number of trailing zero bits (32 when $a0 == 0)
#   clobbers : $a0, $t0  (caller-saved only)
#   preserves : $s0-$s7, $fp, $gp, $ra, $sp
#   stack frame: none needed, so $sp stays 8-byte aligned
#   method: binary decomposition, 16/8/4/2/1 bit blocks, no loops
# ------------------------------------------------------------------
    beq   $a0, $zero, p_zero        # all-zero word -> 32
    nop                             # explicit delay-slot filler

    li    $v0, 0                    # running zero-bit count
    andi  $t0, $a0, 0xFFFF          # low half-word empty?
    bne   $t0, $zero, p_low16
    nop
    srl   $a0, $a0, 16              # yes: skip 16 low bits
    addi  $v0, $v0, 16

p_low16:
    andi  $t0, $a0, 0xFF            # low byte empty?
    bne   $t0, $zero, p_low8
    nop
    srl   $a0, $a0, 8               # yes: skip 8 low bits
    addi  $v0, $v0, 8

p_low8:
    andi  $t0, $a0, 0x0F            # low nibble empty?
    bne   $t0, $zero, p_low4
    nop
    srl   $a0, $a0, 4               # yes: skip 4 low bits
    addi  $v0, $v0, 4

p_low4:
    andi  $t0, $a0, 0x03            # low 2 bits empty?
    bne   $t0, $zero, p_low2
    nop
    srl   $a0, $a0, 2               # yes: skip 2 low bits
    addi  $v0, $v0, 2

p_low2:
    andi  $t0, $a0, 0x01            # bit 0 still clear?
    bne   $t0, $zero, p_ret
    nop
    addi  $v0, $v0, 1               # yes: one more trailing zero

p_ret:
    jr    $ra                       # return path intact, $sp unchanged
    nop

p_zero:
    li    $v0, 32                   # no set bits: full width count
    jr    $ra
    nop