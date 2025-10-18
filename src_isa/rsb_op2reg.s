/*----------------------------------------------------------------
//           RSB avec op2 registre
----------------------------------------------------------------*/
	.text
	.globl	_start 
_start:               
	/* 0x00 Reset Interrupt vector address */
	b	begin
	
	/* 0x04 Undefined Instruction Interrupt vector address */
	b	_bad

begin:
	
	mov r0,#4			/* initialisation : r0 <= 4 */
	mov r1,#4			/* initialisation : r1 <= 4 */
	rsbs r0,r0,r1			/* r0 <= 4 - 4 = 0 et modification flags */
	beq _good			/* branchement vers _good si flag Z = '1' */ 
	bne _bad			/* sinon _bad */

_bad :
	add r0, r0, r0
	nop
_good :
	add r1, r1, r1
	nop
