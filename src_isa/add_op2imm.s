/*----------------------------------------------------------------
//           ADD avec op2 immediat
----------------------------------------------------------------*/
	.text
	.globl	_start 
_start:               
	/* 0x00 Reset Interrupt vector address */
	b	begin
	
	/* 0x04 Undefined Instruction Interrupt vector address */
	b	_bad

begin:
	
	mov r0,#0			/* initialisation : r0 <= '0' */
	add r0,r0,#2			/* r0 <= 0 + 2 = 2 */			
	cmp r0,#2			/* verification si r0 = 2 (modification flags) */
	beq _good			/* branchement vers _good si flag Z = '1' */ 
	bne _bad			/* sinon _bad */

_bad :
	add r0, r0, r0
	nop
_good :
	add r1, r1, r1
	nop
