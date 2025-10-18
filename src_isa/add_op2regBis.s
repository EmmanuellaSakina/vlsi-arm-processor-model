/*----------------------------------------------------------------
//           ADD avec op2 registre
----------------------------------------------------------------*/
	.text
	.globl	_start 
_start:               
	/* 0x00 Reset Interrupt vector address */
	b	begin
	
	/* 0x04 Undefined Instruction Interrupt vector address */
	b	_bad
      
	
	mov r0,#0			/* initialisation : r0 <= '0' */
	mov r1,#2			/* initialisation : r1 <= 2 */
	add r0,r0,r1			/* r0 <= 0 + 2 = 2 */	
	cmp r0,#2			/* verification si r0 = 2 (modification flags) */
	beq _good			/* branchement vers _good si flag Z = '1' */
	bne _bad			/* sinon _bad */

_bad :
	add r0, r0, r0
	nop
_good :
	add r1, r1, r1
	nop
