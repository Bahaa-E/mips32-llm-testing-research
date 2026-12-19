probe:
    # Save caller-saved registers and ensure stack alignment
    addi $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw $ra, 12($sp)             # Save return address
    sw $a0, 8($sp)              # Save $a0 (x)
    sw $a1, 4($sp)              # Save $a1 (y)

    # Load absolute values of x and y into $t0 and $t1
    lw $t0, 8($sp)              # $t0 = x
    lw $t1, 4($sp)              # $t1 = y
    bltz $t0, p_abs_x           # If x < 0, branch to p_abs_x
    nop
    bltz $t1, p_abs_y           # If y < 0, branch to p_abs_y
    nop
    move $a0, $t0               # $a0 = abs(x)
    move $a1, $t1               # $a1 = abs(y)
    j p_gcd_start               # Jump to GCD computation start
    nop

p_abs_x:
    subu $t0, $zero, $t0        # $t0 = -x (abs(x))
    j p_check_y                # Jump to check y
    nop

p_abs_y:
    subu $t1, $zero, $t1        # $t1 = -y (abs(y))
    nop

p_check_y:
    bltz $t1, p_swap            # If y < 0, branch to p_swap
    nop

p_swap:
    move $t2, $t0               # $t2 = x
    move $t0, $t1               # $t0 = y
    move $t1, $t2               # $t1 = x
    nop

p_gcd_start:
    beq $t0, $zero, p_gcd_done  # If x == 0, branch to p_gcd_done
    nop
    beq $t1, $zero, p_gcd_x     # If y == 0, branch to p_gcd_x
    nop

p_gcd_loop:
    blt $t1, $t0, p_gcd_rem     # If y < x, branch to p_gcd_rem
    nop
    subu $t0, $t0, $t1          # x = x - y
    j p_gcd_loop                # Repeat loop
    nop

p_gcd_rem:
    subu $t1, $t1, $t0          # y = y - x
    j p_gcd_loop                # Repeat loop
    nop

p_gcd_x:
    move $v0, $t0               # Return x as GCD
    j p_exit                    # Jump to exit
    nop

p_gcd_done:
    li $v0, 0                   # Return 0 if both x and y are 0
    nop

p_exit:
    # Restore saved registers and return
    lw $a1, 4($sp)              # Restore $a1
    lw $a0, 8($sp)              # Restore $a0
    lw $ra, 12($sp)             # Restore return address
    addi $sp, $sp, 16           # Deallocate stack space
    jr $ra                      # Return to caller
    nop