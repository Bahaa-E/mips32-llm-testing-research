.text
probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save $a0 (x)
    sw      $a1, 4($sp)            # Save $a1 (y)

    # Load absolute values of x and y into $t0 and $t1
    lw      $t0, 8($sp)            # $t0 = x
    lw      $t1, 4($sp)            # $t1 = y
    slt     $t2, $t0, $zero        # Check if x < 0
    sltu    $t3, $t1, $zero        # Check if y < 0 (unsigned compare)
    movn    $t0, $t0, $t2          # $t0 = -$t0 if x < 0
    movn    $t1, $t1, $t3          # $t1 = -$t1 if y < 0 (but since sltu is unsigned, this is a no-op)

    # Compute GCD using Euclidean algorithm
p_gcd_loop:
    beq     $t0, $zero, p_gcd_done # If $t0 == 0, GCD is $t1
    beq     $t1, $zero, p_gcd_done # If $t1 == 0, GCD is $t0
    sltu    $t2, $t0, $t1          # Check if $t0 < $t1
    movn    $t3, $t0, $t2          # $t3 = $t0 if $t0 < $t1, else $t3 = $t1
    subu    $t0, $t1, $t3          # $t0 = abs($t1 - $t3)
    movz    $t1, $t3, $t2          # $t1 = $t3 if $t0 < $t1, else $t1 = $t1
    nop                           # Explicit NOP after control transfer
    b       p_gcd_loop             # Repeat loop
    nop                           # Explicit NOP after control transfer

p_gcd_done:
    # Return GCD in $v0
    move    $v0, $t1

    # Restore saved registers and return
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop                           # Explicit NOP after control transfer