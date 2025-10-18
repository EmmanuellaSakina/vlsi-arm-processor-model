/*----------------------------------------------------------------
//           			MLA
----------------------------------------------------------------*/
	.text
	.globl	_start 
_start:               
	/* 0x00 Reset Interrupt vector address */
	b	begin
	
	/* 0x04 Undefined Instruction Interrupt vector address */
	b	_bad

begin:
	
	mov r0,#2			/* initialisation : r0 <= 2 */
	mov r1,#3			/* initialisation : r1 <= 3 */
	mov r2,#5			/* initialisation : r2 <= 5 */
	mla r0,r0,r1,r2			/* r0 <= (2 * 3) + 5 = 11 */
	cmp r0,#11			/* verification si r0 = 11 */
	beq _good			/* branchement vers _good si flag Z = '1' */ 
	bne _bad			/* sinon _bad */

_bad :
	add r0, r0, r0
	nop
_good :
	add r1, r1, r1
	nop
