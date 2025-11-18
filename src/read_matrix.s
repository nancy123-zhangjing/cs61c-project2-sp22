.globl read_matrix

.text
# ==============================================================================
# FUNCTION: Allocates memory and reads in a binary file as a matrix of integers
#
# FILE FORMAT:
#   The first 8 bytes are two 4 byte ints representing the # of rows and columns
#   in the matrix. Every 4 bytes afterwards is an element of the matrix in
#   row-major order.
# Arguments:
#   a0 (char*) is the pointer to string representing the filename
#   a1 (int*)  is a pointer to an integer, we will set it to the number of rows
#   a2 (int*)  is a pointer to an integer, we will set it to the number of columns
# Returns:
#   a0 (int*)  is the pointer to the matrix in memory
# Exceptions:
#   - If malloc returns an error,
#     this function terminates the program with error code 26
#   - If you receive an fopen error or eof,
#     this function terminates the program with error code 27
#   - If you receive an fclose error or eof,
#     this function terminates the program with error code 28
#   - If you receive an fread error or eof,
#     this function terminates the program with error code 29
# ==============================================================================
read_matrix:

	# Prologue
    addi sp, sp, -32
	sw s0, 0(sp)
	sw s1, 4(sp)
	sw s2, 8(sp)
	sw s3, 12(sp)
	sw s4, 16(sp)
	sw s5, 20(sp)
	sw ra, 24(sp)

	mv s0, a0 #filename
	mv s1, a1 #the address of an integer that record number of rows
	mv s2, a2 #columns
	li a1, 0 # only read
	jal fopen
	li t0, -1
	beq t0, a0, OPEN_FAIL
    mv s3, a0 # record file discriper
	mv a0, s3
	mv a1, s1# put read content to the address in a1
	li a2, 4
	jal fread
	li t0, 4
	bne t0, a0, READ_FAIL
	mv a0, s3
	mv a1, s2 # put read content to the address in a1
	li a2, 4
	jal fread
	li t0, 4
	bne t0, a0, READ_FAIL
	#malloc
	lw t0, 0(s1)
	lw t1, 0(s2)
	mul t3, t0, t1
	slli t4, t3, 2
	mv s5, t4 # record the number of byte to malloc
	mv a0, t4
	jal malloc
	beq a0, x0, MALLOC_FAIL
    mv s4, a0 # the address of allocated memory
    mv a0, s3
	mv a1, s4
	mv a2, s5
	jal fread
	bne a0, s5, READ_FAIL
	mv a0, s3
	jal fclose
	bne x0, a0, CLOSE_FAIL
	mv a0, s4 

	# Epilogue
	lw ra, 24(sp)
	lw s5, 20(sp)
	lw s4, 16(sp)
	lw s3, 12(sp)
	lw s2, 8(sp)
	lw s1, 4(sp)
	lw s0, 0(sp)
	addi sp, sp, 32

	ret

MALLOC_FAIL:
    li a0, 26
    j exit

OPEN_FAIL:
    li a0, 27
    j exit

CLOSE_FAIL:
    li a0, 28
    j exit

READ_FAIL:
    li a0, 29
    j exit