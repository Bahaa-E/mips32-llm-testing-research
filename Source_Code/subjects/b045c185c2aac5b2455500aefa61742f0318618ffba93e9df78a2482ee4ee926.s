probe:
# ---------------------------------------------------------------------
# probe -- floor( (x + y) / 2 ) on 32-bit two's-complement words
#
#   in :  $a0 = x      (32-bit word)
#         $a1 = y      (32-bit word)
#   out:  $v0 = low 32 bits of floor((x + y) / 2)
#
#   Clobbers only caller-saved $t0-$t2 and $v0.
#   $s0-$s7, $fp, $gp, $sp and $ra are never written, so the
#   8-byte-aligned stack and the caller's return path stay intact.
#
#   Why this is exact (no 64-bit carry fixup needed):
#     for every 32-bit value v:      v = 2 * (v >>a 1) + (v & 1)
#     with q = x>>a 1, p = y>>a 1, r = x&1, s = y&1:
#         x + y = 2*(p + q) + (r + s),   r + s in {0,1,2}
#         floor((x+y)/2) = p + q + (r AND s)
#     and p + q + (r AND s) always lies in [-2^31, 2^31-1], so the
#     32-bit sum is the true mathematical value, not a wrapped one.
# ---------------------------------------------------------------------

        sra     $t0, $a0, 1              # t0 = floor(x / 2)   (arithmetic)
        sra     $t1, $a1, 1              # t1 = floor(y / 2)   (arithmetic)
        and     $t2, $a0, $a1            # keep only bits both arguments share
        andi    $t2, $t2, 1              # t2 = (x & 1) AND (y & 1)  -> carry term
        addu    $v0, $t0, $t1            # q + p   (provably no overflow)
        addu    $v0, $v0, $t2            # + carry term = exact floor((x+y)/2)

p_probe_exit:
        jr      $ra                      # return through the saved link
        nop                              # explicit branch delay slot