probe:
        # $a0 = x (32-bit word), $a1 = k (0..31)  ->  $v0 = rotl(x, k)
        # Leaf routine: $sp, $s0-$s7, $fp, $gp are never touched,
        # so the 8-byte-aligned stack and the return path stay intact.

        andi    $t0, $a1, 0x001F          # k = k & 31 (defensive normalisation)

        sllv    $v0, $a0, $t0             # hi = x << k

        sub     $t1, $zero, $t0           # -k ; its low 5 bits are (32 - k) mod 32
        srlv    $t2, $a0, $t1             # lo = x >> (32 - k)
                                          # k = 0 -> shift 0 -> x, so x|x = x (correct)

        or      $v0, $v0, $t2             # $v0 = (x << k) | (x >> (32 - k))

        jr      $ra                       # return to caller
        nop                               # delay-slot filler after control transfer