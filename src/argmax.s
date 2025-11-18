.globl argmax

.text
# =================================================================
# FUNCTION: Given a int array, return the index of the largest
#   element. If there are multiple, return the one
#   with the smallest index.
# Arguments:
#   a0 (int*) is the pointer to the start of the array
#   a1 (int)  is the # of elements in the array
# Returns:
#   a0 (int)  is the first index of the largest element
# Exceptions:
#   - If the length of the array is less than 1,
#     this function terminates the program with error code 36
# =================================================================

argmax:
	# Prologue
    addi sp, sp, -32
	sw s0, 0(sp)
	sw s1, 4(sp)
	sw s2, 8(sp)
	sw s3, 12(sp)
	sw s4, 16(sp)

	ble a1, x0, exit_with_error
	mv s0, a0#start address
	mv s1, a1#length
    lw s2, 0(s0)#max
	mv s3, x0#max_index
	mv s4, a1#remember the length
	mv a0, x0
loop_start:
    beq s1, x0, loop_end
	lw t0, 0(s0)
	ble t0, s2, loop_continue
	mv s2, t0
	sub s3, s4, s1#index
	mv a0, s3

loop_continue:
    addi s0, s0, 4
	addi s1, s1, -1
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
exit_with_error:
   li a0 36
   j exit