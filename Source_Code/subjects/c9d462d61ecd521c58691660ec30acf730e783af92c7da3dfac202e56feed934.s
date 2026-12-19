probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_body
    nop
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop

p_body:
    addiu   $t0, $zero, 0          # i = 0
    addiu   $t1, $zero, 0          # count = 0
    addiu   $t2, $a1, -1           # n - 1
    ble     $t2, $zero, p_done     # skip if length 0 or 1
    nop
p_loop:
    sll     $t3, $t0, 2
    add     $t4, $a0, $t3          # &arr[i]
    lw      $t5, 0($t4)            # arr[i]
    lw      $t6, 4($t4)            # arr[i+1]
    beq     $t5, $zero, p_next     # skip if arr[i] == 0
    nop
    beq     $t6, $zero, p_next     # skip if arr[i+1] == 0
    nop
    sra     $t7, $t5, 31           # sign of arr[i]
    sra     $t8, $t6, 31           # sign of arr[i+1]
    xor     $t9, $t7, $t8          # 1 if signs differ
    beq     $t9, $zero, p_next     # skip if same sign
    nop
    addiu   $t1, $t1, 1            # count++
p_next:
    addiu   $t0, $t0, 1            # i++
    blt     $t0, $t2, p_loop       # i < n-1?
    nop
p_done:
    add     $v0, $t1, $zero
    jr      $ra
    nop