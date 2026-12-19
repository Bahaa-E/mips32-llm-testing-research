probe:
    # If input is zero, return 32
    beq $a0, $zero, p_ret32
     nop

    # Initialize counter
    li  $t0, 0

    # Test bit 0
    andi $t1, $a0, 1
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 1
    andi $t1, $a0, 2
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 2
    andi $t1, $a0, 4
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 3
    andi $t1, $a0, 8
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 4
    andi $t1, $a0, 16
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 5
    andi $t1, $a0, 32
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 6
    andi $t1, $a0, 64
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 7
    andi $t1, $a0, 128
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 8
    andi $t1, $a0, 256
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 9
    andi $t1, $a0, 512
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 10
    andi $t1, $a0, 1024
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 11
    andi $t1, $a0, 2048
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 12
    andi $t1, $a0, 4096
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 13
    andi $t1, $a0, 8192
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 14
    andi $t1, $a0, 16384
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 15
    andi $t1, $a0, 32768
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 16
    andi $t1, $a0, 65536
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 17
    andi $t1, $a0, 131072
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 18
    andi $t1, $a0, 262144
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 19
    andi $t1, $a0, 524288
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 20
    andi $t1, $a0, 1048576
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 21
    andi $t1, $a0, 2097152
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 22
    andi $t1, $a0, 4194304
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 23
    andi $t1, $a0, 8388608
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 24
    andi $t1, $a0, 16777216
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 25
    andi $t1, $a0, 33554432
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 26
    andi $t1, $a0, 67108864
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 27
    andi $t1, $a0, 134217728
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 28
    andi $t1, $a0, 268435456
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 29
    andi $t1, $a0, 536870912
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 30
    andi $t1, $a0, 1073741824
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # Test bit 31
    srli $t1, $a0, 31
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1

    # All 32 bits are zero — unreachable since we checked for zero at entry
    j p_ret32
     nop

p_done:
    move $v0, $t0
    jr   $ra
     nop

p_ret32:
    li  $v0, 32
    jr  $ra
     nop