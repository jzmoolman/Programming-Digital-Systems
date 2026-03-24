.section .reset, "ax"
    br _start

.section .exceptions, "ax"
    addi sp, sp, -12			# reserve spave on stack
    stw  r4, 0(sp)
    stw  r5, 4(sp)
    stw  r6, 8(sp)

	rdctl r4, ipending
	beq r4, r0, internal_int
exteranl_interrupt:
	addi ea, ea, -4         # external interrupts

	movia r4, 0xff200050    # push button MMIO addr
	ldwio r5, 12(r4)        # edge capture register

    andi r6, r5, 0b1
    beq r6, r0, not_button1
button1:
    movia r5, COUNT
	ldw r6, 0(r5)
	addi r6, r6, -1
	stw r6, 0(r5)
	br clear_edge_reg

not_button1:
    andi r6, r5, 0b10
	beq r6, r0, not_button2
button2:
    movia r5, COUNT
	ldw r6, 0(r5)
	addi r6, r6, 1
	stw r6, 0(r5)
	br clear_edge_reg


not_button2:
   # do nothing
clear_edge_reg:


    movi  r5, 0b11          # clear edge captupre register
    stwio r5, 12(r4)

	br done

internal_int:


done:
    ldw  r4, 0(sp)
    ldw  r5, 4(sp)
	ldw  r6, 8(sp)
    addi sp, sp, 12

	eret

.globl _start
_start:
    movia sp, 0x4000000        # initailize stack

    movia r2, 0xff200050       # push button MMIO addr

	movi r3, 0b11
	stwio r3, 12(r2)           # clear edge capture (offset 0xC)

    ldwio r3, 8(r2)             # ready interrupt mask
    ori r3, r3, 0b11            # set  button_0 an _1
    stwio r3, 8(r2)             # write to interrupt mask

    movi r3, 0b1 << 1            # IRQ = 1
    wrctl ienable, r3           # Write IRQ mask

    movi r3, 1                  # global interrupt bit
    wrctl status, r3            # write status

loop:
    movia r2, COUNT
	ldw r3, 0(r2)

	movia r4, 0xff200000
	stwio r3, 0(r4)


    br loop


.data
COUNT: .word 0


