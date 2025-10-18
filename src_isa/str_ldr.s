/*----------------------------------------------------------------
//           			STR, LDR
----------------------------------------------------------------*/
	.text
	.globl	_start 
_start:               
	/* 0x00 Reset Interrupt vector address */
	b	_begin
	
	/* 0x04 Undefined Instruction Interrupt vector address */
	b	_bad

_begin :
	
	mov r0,#2			/* initialisation : r0 <= 2 */
 	str r0,data_adr			/* mem(data_adr) <= 2 */
	ldr r1,data_adr			/* r1 <= mem(data_adr) = 2 */
	cmp r1,r0			/* verification si r1 = r0 */
	beq _good			/* branchement vers _good si flag Z = '1' */ 
	bne _bad			/* sinon _bad */

_bad :
	add r0, r0, r0
	nop
_good :
	add r1, r1, r1
	nop

data_adr :	.word 0x0		/* donnée à l'adresse data_adr ; valeur initiale : 0 */
