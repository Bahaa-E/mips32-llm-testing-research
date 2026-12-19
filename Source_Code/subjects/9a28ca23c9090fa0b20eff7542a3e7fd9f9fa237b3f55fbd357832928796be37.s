.text
probe:
    # Save caller-saved registers and ensure stack alignment
    addi $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw $ra, 12($sp)             # Save return address
    sw $fp, 8($sp)              # Save frame pointer
    move $fp, $sp               # Set frame pointer to current stack pointer

    # Load arguments into working registers
    move $t0, $a0               # t0 = x
    move $t1, $a1               # t1 = y

    # Ensure arguments are non-negative (abs)
    slt $t2, $t0, $zero         # Check if x < 0
    sltu $t3, $t1, $zero        # Check if y < 0 (unsigned comparison)
    bnez $t2, p_negate_x        # If x < 0, negate x
    bnez $t3, p_negate_y        # If y < 0, negate y
    j p_gcd_start               # Both are non-negative, start GCD

p_negate_x:
    subu $t0, $zero, $t0        # Negate x
    j p_gcd_start

p_negate_y:
    subu $t1, $zero, $t1        # Negate y
    j p_gcd_start

p_gcd_start:
    beq $t0, $zero, p_gcd_x_zero # If x == 0, result depends on y
    beq $t1, $zero, p_gcd_y_zero # If y == 0, result depends on x

p_gcd_loop:
    sltu $t2, $t1, $t0          # Compare y < x
    bnez $t2, p_gcd_y_smaller   # If y < x, swap
    divu $t0, $t1               # x = x % y (using divu for remainder)
    mfhi $t0                    # Get remainder in t0
    beqz $t0, p_gcd_done        # If remainder is 0, GCD is y
    j p_gcd_loop                # Continue loop
    nop

p_gcd_y_smaller:
    divu $t1, $t0               # y = y % x (using divu for remainder)
    mfhi $t1                    # Get remainder in t1
    beqz $t1, p_gcd_done        # If remainder is 0, GCD is x
    j p_gcd_loop                # Continue loop
    nop

p_gcd_x_zero:
    move $v0, $t1               # If x == 0, GCD is y
    j p_exit

p_gcd_y_zero:
    move $v0, $t0               # If y == 0, GCD is x
    j p_exit

p_gcd_done:
    move $v0, $t1               # Return GCD in v0

p_exit:
    # Restore saved registers and deallocate stack
    move $sp, $fp               # Restore stack pointer
    lw $fp, 8($sp)              # Restore frame pointer
    lw $ra, 12($sp)             # Restore return address
    addi $sp, $sp, 16           # Deallocate stack space

    jr $ra                      # Return to caller
    nop