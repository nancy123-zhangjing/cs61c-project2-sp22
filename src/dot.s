.globl dot

.text
# =======================================================
# FUNCTION: Dot product of 2 int arrays
# Arguments:
#   a0 (int*) is the pointer to the start of arr0
#   a1 (int*) is the pointer to the start of arr1
#   a2 (int)  is the number of elements to use
#   a3 (int)  is the stride of arr0
#   a4 (int)  is the stride of arr1
# Returns:
#   a0 (int)  is the dot product of arr0 and arr1
# Exceptions:
#   - If the length of the array is less than 1,
#     this function terminates the program with error code 36
#   - If the stride of either array is less than 1,
#     this function terminates the program with error code 37
# =======================================================
dot:

	# Prologue
	addi sp, sp, -32
	sw s0, 0(sp)
	sw s1, 4(sp)
	sw s2, 8(sp)
	sw s3, 12(sp)
	sw s4, 16(sp)

	ble a2, x0, exit_with_error1
	ble a3, x0, exit_with_error2
	ble a4, x0, exit_with_error2
	mv s0, a0#start address1
	mv s1, a1#start address2
	mv s2, a2# number of element
	mv s3, a3# stride1
	mv s4, a4# stride2
	mv a0, x0

loop_start:
    beq s2, x0, loop_end
    lw t0, 0(s0)
	lw t1, 0(s1)
	mul t2, t0, t1
	add a0, a0, t2
	j loop_continue

loop_continue:
    slli t0, s3, 2
	slli t1, s4, 2
	add s0, s0, t0
	add s1, s1, t1
	addi s2, s2, -1
	j loop_start


loop_end:
	# Epilogue
	lw s4, 16(sp)
	lw s3, 12(sp)
	lw s2, 8(sp)
	lw s1, 4(sp)
	lw s0, 0(sp)
	addi sp, sp, 32
	ret
exit_with_error1:
   li a0 36
   j exit

exit_with_error2:
   li a0 37
   j exit