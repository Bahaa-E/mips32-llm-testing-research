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
    bltz    $t0, p_abs_x           # If x < 0, branch to p_abs_x
    nop
    bltz    $t1, p_abs_y           # If y < 0, branch to p_abs_y
    nop
    move    $a0, $t0               # $a0 = abs(x)
    move    $a1, $t1               # $a1 = abs(y)
    j       p_gcd_start            # Jump to GCD computation start
    nop

p_abs_x:
    subu    $t0, $zero, $t0        # $t0 = -x (abs(x))
    j       p_check_y              # Jump to check y
    nop

p_abs_y:
    subu    $t1, $zero, $t1        # $t1 = -y (abs(y))
    nop

p_check_y:
    bltz    $t1, p_abs_x           # If y < 0 after handling x, branch to p_abs_x (to ensure both are positive)
    nop
    move    $a0, $t0               # $a0 = abs(x)
    move    $a1, $t1               # $a1 = abs(y)
    j       p_gcd_start            # Jump to GCD computation start
    nop

p_gcd_start:
    beq     $a0, $zero, p_gcd_done # If x == 0, GCD is y
    nop
    beq     $a1, $zero, p_return_x # If y == 0, GCD is x
    nop

p_gcd_loop:
    bgt     $a0, $a1, p_gcd_x_larger # If x > y, branch to p_gcd_x_larger
    nop
    move    $t0, $a1               # $t0 = y
    subu    $a1, $a0, $a1          # $a1 = y - x
    move    $a0, $t0               # $a0 = y (new x)
    j       p_gcd_loop             # Repeat loop
    nop

p_gcd_x_larger:
    move    $t0, $a0               # $t0 = x
    subu    $a0, $a0, $a1          # $a0 = x - y
    move    $a1, $t0               # $a1 = x (new y)
    j       p_gcd_loop             # Repeat loop
    nop

p_gcd_done:
    move    $a0, $a1               # If x == 0, GCD is y
    nop

p_return_x:
    move    $v0, $a0               # Return GCD in $v0

    # Restore saved registers and return
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop