.globl write_matrix

.text
# ==============================================================================
# FUNCTION: Writes a matrix of integers into a binary file
# FILE FORMAT:
#   The first 8 bytes of the file will be two 4 byte ints representing the
#   numbers of rows and columns respectively. Every 4 bytes thereafter is an
#   element of the matrix in row-major order.
# Arguments:
#   a0 (char*) is the pointer to string representing the filename
#   a1 (int*)  is the pointer to the start of the matrix in memory
#   a2 (int)   is the number of rows in the matrix
#   a3 (int)   is the number of columns in the matrix
# Returns:
#   None
# Exceptions:
#   - If you receive an fopen error or eof,
#     this function terminates the program with error code 27
#   - If you receive an fclose error or eof,
#     this function terminates the program with error code 28
#   - If you receive an fwrite error or eof,
#     this function terminates the program with error code 30
# ==============================================================================
write_matrix:

	# Prologue
    addi sp, sp, -32
	sw s0, 0(sp)
	sw s1, 4(sp)
	sw s2, 8(sp)
	sw s3, 12(sp)
	sw s4, 16(sp)
	sw s5, 20(sp)
	sw s6, 24(sp)
	sw ra, 28(sp)

    mv s0, a0 #filename
	mv s1, a1 # the address of allocated memory
	mv s2, a2 # number of rows
	mv s3, a3 # number of columns

	mv a0, s0
	li a1, 1
	jal fopen
	li t0, -1
	beq t0, a0, OPEN_FAIL
    mv s6, a0 # record file discriper

	#write number of rows and columns to memory
	li a0, 8
	jal malloc
	beq a0, x0 , MALLOC_FAIL
	mv s4, a0 # the address that put the number of rows
	sw s2, 0(s4)
	addi s5, s4, 4# the address that put the number of columns
    sw s3, 0(s5)
	
	#write rows
	mv a0, s6
	mv a1, s4
	li a2, 1
	li a3, 4
	jal fwrite
	li t0, 1
	bne a0, t0, WRITE_FAIL

	#write columns
	mv a0, s6
	mv a1, s5
	li a2, 1
	li a3, 4
	jal fwrite
	li t0, 1
	bne a0, t0, WRITE_FAIL

	#write data
	mv a0, s6
	mv a1, s1
	mul t0, s2, s3
	mv a2, t0
	li a3, 4
	jal fwrite
	mul t0, s2, s3
	bne t0, a0, WRITE_FAIL

	#close file
	mv a0, s6
	jal fclose
	bne x0, a0, CLOSE_FAIL

	# Epilogue
	lw ra, 28(sp)
	lw s6, 24(sp)
	lw s5, 20(sp)
	lw s4, 16(sp)
	lw s3, 12(sp)
	lw s2, 8(sp)
	lw s1, 4(sp)
	lw s0, 0(sp)
	addi sp, sp, 32

	ret

OPEN_FAIL:
    li a0, 27
    j exit

CLOSE_FAIL:
    li a0, 28
    j exit
WRITE_FAIL:
    li a0, 30
	j exit
MALLOC_FAIL:
    li a0, 26
    j exit