library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Decod is
	port(
	-- Exec  operands
			dec_op1			: out Std_Logic_Vector(31 downto 0); -- first alu input  --OKOK A
			dec_op2			: out Std_Logic_Vector(31 downto 0); -- shifter input    --OKOK A
			dec_exe_dest	: out Std_Logic_Vector(3 downto 0); -- Rd destination    --OKOK A
			dec_exe_wb		: out Std_Logic; -- Rd destination write back   A         --OKOK
			dec_flag_wb		: out Std_Logic; -- CSPR modifiy    A                     --OKOK

	-- Decod to mem via exec
			dec_mem_data	: out Std_Logic_Vector(31 downto 0); -- data to MEM   --OKOK A
			dec_mem_dest	: out Std_Logic_Vector(3 downto 0);  --OKOK A
			dec_pre_index 	: out Std_logic;  --OKOK A

			dec_mem_lw		: out Std_Logic;   --OKOK A
			dec_mem_lb		: out Std_Logic;   --OKOK A
			dec_mem_sw		: out Std_Logic;   --OKOK A
			dec_mem_sb		: out Std_Logic;   --OKOK A

	-- Shifter command
			dec_shift_lsl	: out Std_Logic;  --OKOK A
			dec_shift_lsr	: out Std_Logic;  --OKOK A
			dec_shift_asr	: out Std_Logic;  --OKOK A
			dec_shift_ror	: out Std_Logic;  --OKOK A
			dec_shift_rrx	: out Std_Logic;  --OKOK A
			dec_shift_val	: out Std_Logic_Vector(4 downto 0);  --OKOK A
			dec_cy			: out Std_Logic; --OKOK A

	-- Alu operand selection
			dec_comp_op1	: out Std_Logic;  --OKOK A
			dec_comp_op2	: out Std_Logic; --OKOK A
			dec_alu_cy 		: out Std_Logic;  --OKOK A

	-- Exec Synchro
			dec2exe_empty	: out Std_Logic;  --OKOK A
			exe_pop			: in Std_logic; --exec informe qu'il faut passer à l'instruction suivante   --OKOK A

	-- Alu command
			dec_alu_cmd		: out Std_Logic_Vector(1 downto 0);  --OKOK A

	-- Exe Write Back to reg
			exe_res			: in Std_Logic_Vector(31 downto 0);  --OKOK A

			exe_c				: in Std_Logic;  --OKOK A
			exe_v				: in Std_Logic;  --OKOK A
			exe_n				: in Std_Logic;  --OKOK A
			exe_z				: in Std_Logic;  --OKOK A

			exe_dest			: in Std_Logic_Vector(3 downto 0); -- Rd destination   --OKOK A
			exe_wb			: in Std_Logic; -- Rd destination write back  --OKOK A
			exe_flag_wb		: in Std_Logic; -- CSPR modifiy  --OKOK A

	-- Ifetch interface
			dec_pc			: out Std_Logic_Vector(31 downto 0) ; --adresse quittant dec2if (pc) ?   --OKOK A
			if_ir				: in Std_Logic_Vector(31 downto 0) ;  --instruction venant de if2dec? A

	-- Ifetch synchro
			dec2if_empty	: out Std_Logic; -- PC est vide   --OKOK A
			if_pop			: in Std_Logic;  --il y a une adresse dans pc qu'on peut pop ? --OKOK A

			if2dec_empty	: in Std_Logic; -- pas d'instructions dans ir A
			dec_pop			: out Std_Logic; --il y a une instruction dans Ir qu'on peut pop A

	-- Mem Write back to reg
			mem_res			: in Std_Logic_Vector(31 downto 0);  --OKOK A
			mem_dest			: in Std_Logic_Vector(3 downto 0);  --OKOK A
			mem_wb			: in Std_Logic;  --OKOK A
			
	-- global interface
			ck					: in Std_Logic; --A
			reset_n			: in Std_Logic; --A
			vdd				: in bit; --A
			vss				: in bit); --A
end Decod;

----------------------------------------------------------------------

architecture Behavior OF Decod is

component Reg
	port(
	-- Write Port 1 prioritaire
		wdata1		: in Std_Logic_Vector(31 downto 0);
		wadr1			: in Std_Logic_Vector(3 downto 0);
		wen1			: in Std_Logic;

	-- Write Port 2 non prioritaire
		wdata2		: in Std_Logic_Vector(31 downto 0);
		wadr2			: in Std_Logic_Vector(3 downto 0);
		wen2			: in Std_Logic;

	-- Write CSPR Port
		wcry			: in Std_Logic;
		wzero			: in Std_Logic;
		wneg			: in Std_Logic;
		wovr			: in Std_Logic;
		cspr_wb		: in Std_Logic;
		
	-- Read Port 1 32 bits
		reg_rd1		: out Std_Logic_Vector(31 downto 0);
		radr1			: in Std_Logic_Vector(3 downto 0);
		reg_v1		: out Std_Logic;

	-- Read Port 2 32 bits
		reg_rd2		: out Std_Logic_Vector(31 downto 0);
		radr2			: in Std_Logic_Vector(3 downto 0);
		reg_v2		: out Std_Logic;

	-- Read Port 3 32 bits
		reg_rd3		: out Std_Logic_Vector(31 downto 0);
		radr3			: in Std_Logic_Vector(3 downto 0);
		reg_v3		: out Std_Logic;

	-- read CSPR Port
		reg_cry		: out Std_Logic;
		reg_zero		: out Std_Logic;
		reg_neg		: out Std_Logic;
		reg_cznv		: out Std_Logic;
		reg_ovr		: out Std_Logic;
		reg_vv		: out Std_Logic;
		
	-- Invalidate Port 
		inval_adr1	: in Std_Logic_Vector(3 downto 0);
		inval1		: in Std_Logic;

		inval_adr2	: in Std_Logic_Vector(3 downto 0);
		inval2		: in Std_Logic;

		inval_czn	: in Std_Logic;
		inval_ovr	: in Std_Logic;

	-- PC
		reg_pc		: out Std_Logic_Vector(31 downto 0);
		reg_pcv		: out Std_Logic;
		inc_pc		: in Std_Logic;
	
	-- global interface
		ck				: in Std_Logic;
		reset_n		: in Std_Logic;
		vdd			: in bit;
		vss			: in bit);
end component;

component fifo_127b
	port(
		din		: in std_logic_vector(126 downto 0);
		dout		: out std_logic_vector(126 downto 0);

		-- commands
		push		: in std_logic;
		pop		: in std_logic;

		-- flags
		full		: out std_logic;
		empty		: out std_logic;

		reset_n	: in std_logic;
		ck			: in std_logic;
		vdd		: in bit;
		vss		: in bit
	);
end component;

component fifo_32b
	port(
		din		: in std_logic_vector(31 downto 0);
		dout		: out std_logic_vector(31 downto 0);

		-- commands
		push		: in std_logic;
		pop		: in std_logic;

		-- flags
		full		: out std_logic;
		empty		: out std_logic;

		reset_n	: in std_logic;
		ck			: in std_logic;
		vdd		: in bit;
		vss		: in bit
	);
end component;

signal cond		: Std_Logic; --condition d'exécution de l'instruction
signal condv	: Std_Logic; --condition sur les flags
signal operv	: Std_Logic; --condition sur la validité des opérandes

signal regop_t  : Std_Logic; --instruction de traitement des données
signal mult_t   : Std_Logic; --instruction de multiplication 
signal swap_t   : Std_Logic; --instruction de swap
signal trans_t  : Std_Logic; --instruction de transfert
signal mtrans_t : Std_Logic; -- instruction de transfert multiple
signal branch_t : Std_Logic; -- instruction de branchement 

-- regop instructions
signal and_i  : Std_Logic;
signal eor_i  : Std_Logic;
signal sub_i  : Std_Logic;
signal rsb_i  : Std_Logic;
signal add_i  : Std_Logic;
signal adc_i  : Std_Logic;
signal sbc_i  : Std_Logic;
signal rsc_i  : Std_Logic;
signal tst_i  : Std_Logic;
signal teq_i  : Std_Logic;
signal cmp_i  : Std_Logic;
signal cmn_i  : Std_Logic;
signal orr_i  : Std_Logic;
signal mov_i  : Std_Logic;
signal bic_i  : Std_Logic;
signal mvn_i  : Std_Logic;

-- mult instruction
signal mul_i  : Std_Logic;
signal mla_i  : Std_Logic;

-- trans instruction
signal ldr_i  : Std_Logic;
signal str_i  : Std_Logic;
signal ldrb_i : Std_Logic;
signal strb_i : Std_Logic;

-- mtrans instruction
signal ldm_i  : Std_Logic;
signal stm_i  : Std_Logic;

-- branch instruction
signal b_i    : Std_Logic;
signal bl_i   : Std_Logic;

-- link
signal blink    : Std_Logic;

-- Multiple transferts
signal mtrans_shift : Std_Logic;

signal mtrans_mask_shift : Std_Logic_Vector(15 downto 0);
signal mtrans_mask : Std_Logic_Vector(15 downto 0):= X"0001";
signal mtrans_list : Std_Logic_Vector(15 downto 0); -- liste des registres à transférer 
signal mtrans_1un : Std_Logic; -- il y a un registre à transférer ?
signal mtrans_loop_adr : Std_Logic;
signal mtrans_nbr : Std_Logic_Vector(4 downto 0);
signal mtrans_rd : Std_Logic_Vector(3 downto 0); -- registre de destination 

-- RF read ports
signal radr1 : Std_Logic_Vector(3 downto 0);  --OKOK
signal rdata1 : Std_Logic_Vector(31 downto 0);  --OKOK
signal rvalid1 : Std_Logic;  --OKOK

signal radr2 : Std_Logic_Vector(3 downto 0);  --OKOK
signal rdata2 : Std_Logic_Vector(31 downto 0);  --OKOK
signal rvalid2 : Std_Logic;  --OKOK

signal radr3 : Std_Logic_Vector(3 downto 0);  --OKOK
signal rdata3 : Std_Logic_Vector(31 downto 0);  --OKOK
signal rvalid3 : Std_Logic; --OKOK

-- RF inval ports
signal inval_exe_adr : Std_Logic_Vector(3 downto 0);  --OKOKII
signal inval_exe : Std_Logic;  --OKOKII

signal inval_mem_adr : Std_Logic_Vector(3 downto 0);  --OKOKII
signal inval_mem : Std_Logic;  --OKOKII

-- Flags
signal cry	: Std_Logic; --OKOKII
signal zero	: Std_Logic; --OKOKII
signal neg	: Std_Logic; --OKOKII
signal ovr	: Std_Logic; --OKOKII

signal reg_cznv : Std_Logic;  --OKOKII
signal reg_vv : Std_Logic;  --OKOKII

signal inval_czn : Std_Logic;  --OKOKII
signal inval_ovr : Std_Logic;  --OKOKII

-- PC
signal reg_pc : Std_Logic_Vector(31 downto 0);  --OKOKII
signal reg_pcv : Std_Logic;  --OKOKII
signal inc_pc : Std_Logic;  --OKOKII  --A VERIFIER

-- FIFOs
signal dec2if_full : Std_Logic;  --OKOKII
signal dec2if_push : Std_Logic;  --OKOKII

signal dec2exe_full : Std_Logic;  --OKOKII
signal dec2exe_push : Std_Logic;  --OKOKII

signal if2dec_pop : Std_Logic; --II

-- Exec  operands
signal op1			: Std_Logic_Vector(31 downto 0);  --OKOKII
signal op2			: Std_Logic_Vector(31 downto 0); --OKOKII
signal alu_dest	: Std_Logic_Vector(3 downto 0); --OKOKII
signal alu_wb		: Std_Logic; --OKOKII
signal flag_wb		: Std_Logic; --OKOKII

signal offset32	: Std_Logic_Vector(31 downto 0); --OKOKII

-- Decod to mem via exec
signal mem_data	: Std_Logic_Vector(31 downto 0);  --SUSPECT
signal ld_dest		: Std_Logic_Vector(3 downto 0); --OKOKII
signal pre_index 	: Std_logic; --OKOKII

signal mem_lw		: Std_Logic; --OKOKII
signal mem_lb		: Std_Logic; --OKOKII
signal mem_sw		: Std_Logic; --OKOKII
signal mem_sb		: Std_Logic; --OKOKII

-- Shifter command
signal shift_lsl	: Std_Logic; --OKOKII
signal shift_lsr	: Std_Logic; --OKOKII
signal shift_asr	: Std_Logic; --OKOKII
signal shift_ror	: Std_Logic; --OKOKII
signal shift_rrx	: Std_Logic; --OKOKII
signal shift_val	: Std_Logic_Vector(4 downto 0); --OKOKII
signal cy			: Std_Logic; -- SUSPECT 

-- Alu operand selection
signal comp_op1	: Std_Logic; --OKOKII
signal comp_op2	: Std_Logic; --OKOKII
signal alu_cy 		: Std_Logic; --OKOKII

-- Alu command
signal alu_cmd		: Std_Logic_Vector(1 downto 0); --OKOKII

-- DECOD FSM

type state_type is (FETCH, RUN, BRANCH, LINK, MTRANS);
signal cur_state, next_state : state_type;

signal debug_state : Std_Logic_Vector(3 downto 0) := X"0";

begin

	dec2exec : entity work.fifo_127b
	port map (	din(126) => pre_index,
					din(125 downto 94) => op1,
					din(93 downto 62)	 => op2,
					din(61 downto 58)	 => alu_dest,
					din(57)	 => alu_wb,
					din(56)	 => flag_wb,

					din(55 downto 24)	 => rdata3,
					din(23 downto 20)	 => ld_dest,
					din(19)	 => mem_lw,
					din(18)	 => mem_lb,
					din(17)	 => mem_sw,
					din(16)	 => mem_sb,

					din(15)	 => shift_lsl,
					din(14)	 => shift_lsr,
					din(13)	 => shift_asr,
					din(12)	 => shift_ror,
					din(11)	 => shift_rrx,
					din(10 downto 6)	 => shift_val,
					din(5)	 => cry,

					din(4)	 => comp_op1,
					din(3)	 => comp_op2,
					din(2)	 => alu_cy,

					din(1 downto 0)	 => alu_cmd,

					dout(126)	 => dec_pre_index,
					dout(125 downto 94)	 => dec_op1,
					dout(93 downto 62)	 => dec_op2,
					dout(61 downto 58)	 => dec_exe_dest,
					dout(57)	 => dec_exe_wb,
					dout(56)	 => dec_flag_wb,

					dout(55 downto 24)	 => dec_mem_data,
					dout(23 downto 20)	 => dec_mem_dest,
					dout(19)	 => dec_mem_lw,
					dout(18)	 => dec_mem_lb,
					dout(17)	 => dec_mem_sw,
					dout(16)	 => dec_mem_sb,

					dout(15)	 => dec_shift_lsl,
					dout(14)	 => dec_shift_lsr,
					dout(13)	 => dec_shift_asr,
					dout(12)	 => dec_shift_ror,
					dout(11)	 => dec_shift_rrx,
					dout(10 downto 6)	 => dec_shift_val,
					dout(5)	 => dec_cy,

					dout(4)	 => dec_comp_op1,
					dout(3)	 => dec_comp_op2,
					dout(2)	 => dec_alu_cy,

					dout(1 downto 0)	 => dec_alu_cmd,

					push		 => dec2exe_push,
					pop		 => exe_pop,

					empty		 => dec2exe_empty,
					full		 => dec2exe_full,

					reset_n	 => reset_n,
					ck			 => ck,
					vdd		 => vdd,
					vss		 => vss);

	dec2if : entity work.fifo_32b
	port map (	din	=> reg_pc,
					dout	=> dec_pc,

					push		 => dec2if_push,
					pop		 => if_pop,

					empty		 => dec2if_empty,
					full		 => dec2if_full,

					reset_n	 => reset_n,
					ck			 => ck,
					vdd		 => vdd,
					vss		 => vss);

	reg_inst  :  entity work.Reg
	port map(	wdata1		=> exe_res,
					wadr1			=> exe_dest,
					wen1			=> exe_wb,
                                          
					wdata2		=> mem_res,
					wadr2			=> mem_dest,
					wen2			=> mem_wb,
                                          
					wcry			=> exe_c,
					wzero			=> exe_z,
					wneg			=> exe_n,
					wovr			=> exe_v,
					cspr_wb		=> exe_flag_wb,
					               
					reg_rd1		=> rdata1,
					radr1			=> radr1,
					reg_v1		=> rvalid1,
                                          
					reg_rd2		=> rdata2,
					radr2			=> radr2,
					reg_v2		=> rvalid2,
                                          
					reg_rd3		=> rdata3,
					radr3			=> radr3,
					reg_v3		=> rvalid3,
                                          
					reg_cry		=> cry,
					reg_zero		=> zero,
					reg_neg		=> neg,
					reg_ovr		=> ovr,
					               
					reg_cznv		=> reg_cznv,
					reg_vv		=> reg_vv,
                                          
					inval_adr1	=> inval_exe_adr,
					inval1		=> inval_exe,
                                          
					inval_adr2	=> inval_mem_adr,
					inval2		=> inval_mem,
                                          
					inval_czn	=> inval_czn,
					inval_ovr	=> inval_ovr,
                                          
					reg_pc		=> reg_pc,
					reg_pcv		=> reg_pcv,
					inc_pc		=> inc_pc,
				                              
					ck				=> ck,
					reset_n		=> reset_n,
					vdd			=> vdd,
					vss			=> vss);


-- Execution condition

-- vaut 1 si c'est une instruction conditionnée si non vaut 0 -- vaut 1 si prédicat  vrai
	cond <= '1' when	((if_ir(31 downto 28) = X"0" and zero = '1') or
							(if_ir(31 downto 28) = X"1" and zero = '0') or
							(if_ir(31 downto 28) = X"2" and cry = '1')  or
							(if_ir(31 downto 28) = X"3" and cry = '0')  or
							(if_ir(31 downto 28) = X"4" and neg = '1')  or
							(if_ir(31 downto 28) = X"5" and neg = '0')  or
							(if_ir(31 downto 28) = X"6" and ovr = '1')  or
							(if_ir(31 downto 28) = X"7" and ovr = '0')  or
							(if_ir(31 downto 28) = X"8" and cry = '1' and zero='0')  or
							(if_ir(31 downto 28) = X"9" and (cry = '0' or zero='1'))  or
							(if_ir(31 downto 28) = X"A" and neg = ovr)  or
							(if_ir(31 downto 28) = X"B" and (not(neg = ovr)))  or
							(if_ir(31 downto 28) = X"C" and zero= '0' and (neg = ovr))  or
							(if_ir(31 downto 28) = X"D" and (zero= '1' or (not(neg = ovr))))  or
							(if_ir(31 downto 28) = X"E")) 
							else '0';

-- vaut 1 si on ne lit pas les flags pour exécuter une instruction si non vaut le bit de validation de czn ou v
	condv <= '1'		when if_ir(31 downto 28) = X"E" else
				reg_cznv	when ((if_ir(31 downto 28) = X"0") or
								 (if_ir(31 downto 28) = X"1") or
								 (if_ir(31 downto 28) = X"2") or
								 (if_ir(31 downto 28) = X"3") or
								 (if_ir(31 downto 28) = X"4") or
								 (if_ir(31 downto 28) = X"5") or
								 (if_ir(31 downto 28) = X"6") or
								 (if_ir(31 downto 28) = X"7") or
								 (if_ir(31 downto 28) = X"8") or
								 (if_ir(31 downto 28) = X"9")) else 
				reg_vv      when  ((if_ir(31 downto 28) = X"A") or
								  (if_ir(31 downto 28) = X"B") or
								  (if_ir(31 downto 28) = X"C") or
								  (if_ir(31 downto 28) = X"D")) else  '0' ;



-- decod instruction type

	regop_t <= '1' when	if_ir(27 downto 26) = "00" and
								mult_t = '0' and swap_t = '0' else '0';
	mult_t <= '1' when	if_ir(27 downto 22) = "000000" and
								if_ir(7 downto 4) = "1001" else '0';
	swap_t <= '1' when	if_ir(27 downto 23) = "00010" and
								if_ir(11 downto 4) = "00001001" else '0';
	trans_t  <= '1' when	if_ir(27 downto 26) = "01" else '0';

	mtrans_t <= '1' when	if_ir(27 downto 25) = "100" else '0' ;
	
	branch_t <= '1' when	if_ir(27 downto 25) = "101" else '0' ;
	

-- decod regop opcode

	and_i <= '1' when regop_t = '1' and if_ir(24 downto 21) = X"0" else '0';
	eor_i <= '1' when regop_t = '1' and if_ir(24 downto 21) = X"1" else '0'; 
	sub_i <= '1' when regop_t = '1' and if_ir(24 downto 21) = X"2" else '0'; 
	rsb_i <= '1' when regop_t = '1' and if_ir(24 downto 21) = X"3" else '0'; 
	add_i <= '1' when regop_t = '1' and if_ir(24 downto 21) = X"4" else '0';
	adc_i <= '1' when regop_t = '1' and if_ir(24 downto 21) = X"5" else '0';
	sbc_i <= '1' when regop_t = '1' and if_ir(24 downto 21) = X"6" else '0';
	rsc_i <= '1' when regop_t = '1' and if_ir(24 downto 21) = X"7" else '0';
	tst_i <= '1' when regop_t = '1' and if_ir(24 downto 21) = X"8" else '0';
	teq_i <= '1' when regop_t = '1' and if_ir(24 downto 21) = X"9" else '0';
	cmp_i <= '1' when regop_t = '1' and if_ir(24 downto 21) = X"A" else '0';
	cmn_i <= '1' when regop_t = '1' and if_ir(24 downto 21) = X"B" else '0';
	orr_i <= '1' when regop_t = '1' and if_ir(24 downto 21) = X"C" else '0';
	mov_i <= '1' when regop_t = '1' and if_ir(24 downto 21) = X"D" else '0';
	bic_i <= '1' when regop_t = '1' and if_ir(24 downto 21) = X"E" else '0';
	mvn_i <= '1' when regop_t = '1' and if_ir(24 downto 21) = X"F" else '0';

-- mult instruction

	mul_i <= '1' when mult_t = '1' and if_ir (21) = '0' else '0';
	mla_i <= '1' when mult_t = '1' and if_ir (21) = '1' else '0';

-- trans instruction

 	ldr_i  <= '1' when trans_t = '1' and if_ir (22) = '0' and if_ir (20) = '1' else '0';
 	str_i  <= '1' when trans_t = '1' and if_ir (22) = '0' and if_ir (20) = '0' else '0';
 	ldrb_i <= '1' when trans_t = '1' and if_ir (22) = '1' and if_ir (20) = '1' else '0';
 	strb_i <= '1' when trans_t = '1' and if_ir (22) = '1' and if_ir (20) = '0' else '0';

-- mtrans instruction

	ldm_i  <= '1' when mtrans_t = '1' and if_ir (20) = '1' else '0';
	stm_i  <= '1' when mtrans_t = '1' and if_ir (20) = '0' else '0';


-- branch instruction

	b_i  <= '1' when branch_t = '1' and if_ir (24) = '0' else '0';
	bl_i <= '1' when branch_t = '1' and if_ir (24) = '1' else '0';

-- gestion signaux sortis de la MAE
	sub_i <= '1' when blink = '1' ;

-- Decode interface operands
	op1 <=	reg_pc		when (branch_t = '1' or blink = '1')					
		else X"00000000" when (mov_i = '1' or mvn_i = '1')
		else X"0000"&mtrans_mask_shift when mtrans_loop_adr = '1'--demander à Ahmed
		else rdata1;
	

	offset32 <= "00000000"&if_ir(23 downto 0)	when (branch_t = '1' and if_ir(23) = '0') 
				else "11111111"&if_ir(23 downto 0)	when (branch_t = '1' and if_ir(23) = '1') 
				else X"00000000";	

	op2	<= X"000000"&if_ir(7 downto 0) when ((regop_t = '1' and if_ir(25) = '1' ) ) --and?
			else X"00000"&if_ir(11 downto 0) when (trans_t = '1' and if_ir(25) = '0')--dans le cas de op2 immédiat 
			else offset32 when (branch_t = '1') --else X"00000004" when (blink = '1') -- j envoie 4 pour le calcul de l adresse de retour
			else rdata2;

 
	alu_dest <= "1111" when (b_i ='1' or bl_i ='1'  or blink = '1') else if_ir(15 downto 12) when (regop_t = '1' )
						else if_ir(19 downto 16) when ((trans_t = '1' or mtrans_t = '1') and if_ir(21) = '1') 
					else if_ir(19 downto 16);

	-- opérations pour lesquelles on écrit dans le banc de registre le résultat de l'alu				
	alu_wb	<= '1' 	when ((regop_t = '1' and tst_i = '0' and teq_i = '0' and cmp_i = '0' and cmn_i ='0') -- regop modifiant le banc de registre
						or(branch_t = '1') or (mult_t = '1')
						or (trans_t = '1' and if_ir(21) = '1' )	--transfert avec un write back
						or(mtrans_t = '1' and if_ir(21) = '1' )) --transfert multiple avec un write back			
					else '0';
	
	--opérations modifiant les flags 
	flag_wb	<= inval_czn or inval_ovr;

	--INDICATEUR ANCIEN FLOT OU NOUVEAU FLOT , TANT QUE JE DETECTE UN BT JE CHANGE DE FLOT, TANT QUE J AI PAS DE FLOT COURANT JE JETE; FLOT : VALEURS SUCCESSIFS DE PC 

-- reg read
	radr1 <= "0000"  when (mov_i = '1' or mvn_i = '1')
			else if_ir (19 downto 16) when ((regop_t = '1' or trans_t = '1' or mtrans_t ='1'))
			else  if_ir (3 downto 0) when (mult_t ='1') --Rm
			else "1111" when (blink = '1')
			else "1111"; --pour un branchement
				
	radr2 <= if_ir(3 downto 0) when ((regop_t = '1' and if_ir(25) = '0') or (trans_t = '1' and if_ir(25) = '1') ) 
			else if_ir(11 downto 8) when (mult_t ='1') -- Rs
			else mtrans_rd when ( stm_i = '1' )
			else "1111";
			
--pour le transfert multiple, je dois lire le premier bit à 1 
	
	radr3 <= if_ir(11 downto 8) when((regop_t = '1' and if_ir(25) = '0' and if_ir(4) = '1') or(trans_t = '1' and if_ir(25) = '1'and if_ir(4) = '1') )
			else if_ir(15 downto 12) when (mla_i = '1') --Rn
			else "1111";

-- Reg Invalid

	inval_exe_adr <= "1111" when ((b_i ='1' or bl_i ='1' or blink = '1'))
					else if_ir(19 downto 16) when (mult_t ='1' or ((trans_t = '1' or mtrans_t = '1') and if_ir(21) = '1')) -- pour une instruction de transfert avec un wback
					else if_ir(15 downto 12);

	inval_exe <=	'1'	when (((regop_t = '1' and tst_i = '0' and teq_i = '0' and cmp_i = '0' and cmn_i = '0') --vaut 1 si on va écrire dans un banc de registre suite à une indtruvrction			else '0';
							or (mult_t ='1') or ((trans_t = '1' or mtrans_t = '1') and if_ir(21) = '1') or (branch_t = '1') or (blink = '1')))
						else '0';

	inval_mem_adr <= if_ir (15 downto 12) when (trans_t ='1' and if_ir(20) = '1') --pour un ld simple
					else mtrans_rd; -- pour un ld multiple

	inval_mem <= '1' when ( (ldr_i ='1' or ldrb_i = '1' or ldm_i = '1'))
					else '0';

	inval_czn <= '1' when (((regop_t = '1' and if_ir(20) = '1') or(mult_t = '1' and if_ir(20) = '1') or (cmp_i = '1') or (cmn_i = '1')
							or (tst_i = '1') or (teq_i = '1') 
	))
				else '0';
			

	inval_ovr <= '1' when ((((sub_i = '1' or rsb_i = '1' or add_i ='1' or adc_i = '1' or sbc_i = '1' or rsc_i = '1' ) and (if_ir(20) = '1')) 
							or (cmp_i ='1') or (cmn_i ='1') or (mult_t = '1' and if_ir(20) = '1')))
				else '0'; --lorsque c'est une instruction arithmétique et le flag v peut éventuellement être modifié

-- operand validite

	operv <= '1' when  ((rvalid1 = '1' and regop_t = '1' and if_ir(25) = '1' ) -- rn valide pour op2 immédiat
						or (rvalid1 = '1' and rvalid2 = '1' and regop_t ='1' and if_ir(25) = '0') -- rn et rm valide si op2 registre
						or (rvalid1 = '1' and rvalid2 = '1' and rvalid3 = '1' and regop_t = '1' and if_ir(25) = '0' and if_ir(4) = '1' )--rn,rm,rs valides pour un décalage
						or (reg_pcv = '1' and (branch_t = '1' or blink = '1')) -- pc valide pour un branchement 
						or (rvalid1 = '1' and trans_t = '1' and if_ir(25) = '0') -- rn valide pour op2 immédiat  
						or (rvalid1 = '1' and rvalid2 = '1' and trans_t ='1' and if_ir(25) = '1') --rn et rm valides si op2 registre
						or (rvalid1 = '1' and rvalid2 = '1'and rvalid3 = '1' and trans_t = '1' and if_ir(25) = '1' and if_ir(4) = '1' )--rn,rm,rs valides pour un décalage
						or (rvalid1 = '1' and rvalid2 = '1' and rvalid3 = '1'  and mla_i = '1')-- rn, rm et rs valides pour une multiplication avec reste non nul 
						or (rvalid1 = '1' and rvalid2 = '1' and mul_i = '1')-- rm et rs valides pour une multiplication avec reste nul
						or (rvalid1 = '1' and mtrans_t = '1' and if_ir (20)='1') --rn valide pour un load multiple
						or (rvalid1 = '1' and rvalid2 = '1' and mtrans_t = '1' and if_ir (20)='0' ) --rn et rd2 par lequel passent la liste des registres valides
						or (mov_i = '1' and if_ir(25) = '1') -- toujours valide dans le cas d'un mov avec op2 immédiat
						or (mvn_i = '1' and if_ir(25) = '1'))
				else '0';

-- Decode to mem interface 
	

	ld_dest <= mtrans_rd;
	pre_index <= '1' when (if_ir(24) = '1' and (trans_t = '1' or mtrans_t = '1')) else '0';

	mem_lw <= ldr_i or ldm_i; -- pour un load simple ou multiple 
	mem_lb <= ldrb_i;
	mem_sw <= str_i or stm_i;
	mem_sb <= strb_i;

-- Shifter command

	shift_lsl <= '1' when ( regop_t = '1' and if_ir(25) = '0' and if_ir(6 downto 5) = "00") 
						or ( trans_t = '1' and if_ir(25) = '1' and if_ir(6 downto 5) = "00") or (branch_t = '1') else '0';

	shift_lsr <= '1' when (( regop_t = '1' and if_ir(25) = '0' and if_ir(6 downto 5) = "01") 
						or ( trans_t = '1' and if_ir(25) = '1' and if_ir(6 downto 5) = "01")) else '0';
	
	shift_asr <= '1' when (( regop_t = '1' and if_ir(25) = '0' and if_ir(6 downto 5) = "10") 
						or ( trans_t = '1' and if_ir(25) = '1' and if_ir(6 downto 5) = "10"))else '0';
	
	shift_ror <= '1' when ( (regop_t = '1' and if_ir(25) = '0' and if_ir(6 downto 5) = "11") 
						or ( trans_t = '1' and if_ir(25) = '1' and if_ir(6 downto 5) = "11")
						or (regop_t = '1' and if_ir(25) = '1' )) -- dans le cas de op2 immédiat , faire un ROR avec le rotval*2
						else '0';
	
	shift_rrx <= '1' when (( regop_t = '1' and if_ir(25) = '0' and if_ir(6 downto 5) = "11" and if_ir(11 downto 7) = "00000") 
						or ( trans_t = '1' and if_ir(25) = '1' and if_ir(6 downto 5) = "11" and if_ir(11 downto 7) = "00000")) else '0';

	shift_val <= "00010" when branch_t = '1' else if_ir(11 downto 7) when ((regop_t = '1' and if_ir(25) = '0' and if_ir(4) = '0') 
							or (trans_t = '1' and if_ir(25) = '1' and if_ir(4) = '0')) 
						else (if_ir(11 downto 8)&'0') when (regop_t = '1' and if_ir(25) = '1')
						else "00000";

-- Alu operand selection
	comp_op1	<= '1' when (rsb_i = '1' or rsc_i = '1') else '0';         --première opérande inversée si 1
	comp_op2	<=	'1' when (sub_i = '1' or sbc_i ='1' or cmp_i = '1' or bic_i = '1' or mvn_i= '1'	) else '0';		--deuxième opérande inversée si 1

	alu_cy <=	'1'	when (sub_i = '1' or rsb_i ='1' or sbc_i = '1' or rsc_i ='1' or cmp_i = '1') else '0'; --ajouter une retenue entrante à l'alu à chaque fois qu'on fait un moins (complément à deux)

-- Alu command

	alu_cmd <=	"11" when (eor_i = '1' or teq_i = '1')  else "10" when (orr_i = '1') else "01" when (and_i = '1' or tst_i ='1' or bic_i ='1' )
				else "00";
-- Mtrans reg list


--registre à décalage où la sortie est mtrans_mask , mettre aussi à jour mtrans_nbr qui est le nombre de registre à transférer
	process (ck)
	begin
		if (rising_edge(ck)) then
			if (reset_n = '0') then 
				mtrans_mask <= X"0001";
			else
				mtrans_mask <= mtrans_mask (14 downto 0)&'0';
			end if;
		else
			mtrans_mask <= mtrans_mask;
		end if;
	end process;

	--mtranslask à 1 pour un registre qui vient d'être lu 

	mtrans_mask_shift <= X"FFFE" when if_ir(0) = '1' and mtrans_mask(0) = '1' else
								X"FFFC" when if_ir(1) = '1' and mtrans_mask(1) = '1' else
								X"FFF8" when if_ir(2) = '1' and mtrans_mask(2) = '1' else
								X"FFF0" when if_ir(3) = '1' and mtrans_mask(3) = '1' else
								X"FFE0" when if_ir(4) = '1' and mtrans_mask(4) = '1' else
								X"FFC0" when if_ir(5) = '1' and mtrans_mask(5) = '1' else
								X"FF80" when if_ir(6) = '1' and mtrans_mask(6) = '1' else
								X"FF00" when if_ir(7) = '1' and mtrans_mask(7) = '1' else
								X"FE00" when if_ir(8) = '1' and mtrans_mask(8) = '1' else
								X"FC00" when if_ir(9) = '1' and mtrans_mask(9) = '1' else
								X"F800" when if_ir(10) = '1' and mtrans_mask(10) = '1' else
								X"F000" when if_ir(11) = '1' and mtrans_mask(11) = '1' else
								X"E000" when if_ir(12) = '1' and mtrans_mask(12) = '1' else
								X"C000" when if_ir(13) = '1' and mtrans_mask(13) = '1' else
								X"8000" when if_ir(14) = '1' and mtrans_mask(14) = '1' else
								X"0000";

	mtrans_list <= if_ir(15 downto 0) and mtrans_mask; --mtranslist contient uniquement le registre courant qui est entrain d'etre lu 

	process (mtrans_list)
	begin
	end process;

	mtrans_1un <= '1' when mtrans_nbr = "00001" else '0';

	mtrans_rd <=	X"0" when mtrans_list(0) = '1' else -- adressse du registre à transférer
						X"1" when mtrans_list(1) = '1' else
						X"2" when mtrans_list(2) = '1' else
						X"3" when mtrans_list(3) = '1' else
						X"4" when mtrans_list(4) = '1' else
						X"5" when mtrans_list(5) = '1' else
						X"6" when mtrans_list(6) = '1' else
						X"7" when mtrans_list(7) = '1' else
						X"8" when mtrans_list(8) = '1' else
						X"9" when mtrans_list(9) = '1' else
						X"A" when mtrans_list(10) = '1' else
						X"B" when mtrans_list(11) = '1' else
						X"C" when mtrans_list(12) = '1' else
						X"D" when mtrans_list(13) = '1' else
						X"E" when mtrans_list(14) = '1' else
						X"F";

-- FSM

process (ck)
begin

if (rising_edge(ck)) then
	if (reset_n = '0') then
		cur_state <= FETCH;
	else
		cur_state <= next_state;
	end if;
end if;

end process;

inc_pc <= dec2if_push;

--rappel, les sorties sont mises à jour avec les transitions
--state machine process.
process (cur_state, dec2if_full, cond, condv, operv, dec2exe_full, if2dec_empty, reg_pcv, bl_i,
		branch_t, and_i, eor_i, sub_i, rsb_i, add_i, adc_i, sbc_i, rsc_i, orr_i, mov_i, bic_i,
		mvn_i, ldr_i, ldrb_i, ldm_i, stm_i, if_ir, mtrans_rd, mtrans_mask_shift) -- NE MANQUE T-IL PAS str_i ou strb_i
begin
	case cur_state is

	when FETCH =>
		debug_state <= X"1";
		if2dec_pop <= '0';     -- pas d'instruction à décoder
		dec2exe_push <= '0';   -- rien dans la fifo vers exe 
		blink <= '0';			-- pas d'appel de fonction
		mtrans_shift <= '0';    -- pas de transfert multiple
		mtrans_loop_adr <= '0';

		if (dec2if_full = '0' and reg_pcv = '1') then --la fifo decvers i pas pleine et pc valide , une valeur de pu être écrite
			dec2if_push <= '1';
			next_state <= RUN; 
			 -- une instruction vient d'être mise dans pc? mais il faut des oper valides
		else
			next_state <= FETCH ; 
			--dec2if_push <= '0';
		end if;
	
	when RUN => 
		debug_state <= X"2";
		

		-- codage T1: si ifDec vide ou decExe plein ou predicat invalide, on envoie une instruction dans IFETCH à condition que decIf ne soit pas pleine
		
		if ((if2dec_empty = '1' or dec2exe_full = '1' or cond = '0')) then 
			if(if2dec_empty = '0') then if2dec_pop <= '1'; else  if2dec_pop <= '0'; end if;
			if(dec2exe_full = '0') then dec2exe_push <= '1'; else dec2exe_push <= '0'; end if;
			if(dec2if_full = '0') then dec2if_push <= '1'; else dec2if_push <= '0'; end if;
			blink <= '0';			-- pas d'appel de fonction
			mtrans_shift <= '0';    -- pas de transfert multiple
			mtrans_loop_adr <= '0';

			next_state <= RUN; 
		else
			
			if (regop_t = '1' or ldr_i = '1' or ldrb_i = '1') then  --(and_i = '1' or eor_i='1' or sub_i='1' or rsb_i = '1' or add_i = '1' or adc_i = '1' or sbc_i = '1' or rsc_i = '1' or orr_i = '1' or mov_i = '1' or bic_i = '1' or mvn_i = '1' or ldr_i = '1' or ldrb_i = '1' )) then 
				
				blink <= '0';			-- pas d'appel de fonction
				mtrans_shift <= '0';    -- pas de transfert multiple
				mtrans_loop_adr <= '0';
				
				next_state <= RUN; 
				--codage T2
				if(cond = '0' ) then -- si prédicat faux
					dec2exe_push <= '0'; -- instruction rejetée , pas envoyé dans decExe
					if(if2dec_empty = '0') then if2dec_pop <= '1'; --si ifdec pas vide, on pop une nouvelle instruction à décoder
					else if2dec_pop <= '0';
					end if;

					if(dec2if_full = '0' and reg_pcv = '1') then dec2if_push <= '1'; --si dec2if pas pleine, on y rentre une nouvelle adresse
					else dec2if_push <= '0';
					end if;
				
				--codage T3
				else  --prédicat vrai
					if (dec2exe_full = '0' and operv = '1') then dec2exe_push <= '1'; --on envoie l'instruction décodée dans decExe s'il y a de la place et que c'est valide
					else dec2exe_push <= '0';
					end if;

					if(if2dec_empty = '0') then if2dec_pop <= '1'; --si ifdec pas vide, on pop une nouvelle instruction à décoder
					else if2dec_pop <= '0';
					end if;

					if(dec2if_full = '0' and reg_pcv = '1') then dec2if_push <= '1'; --si dec2if pas pleine, on y rentre une nouvelle adresse
					else dec2if_push <= '0';
					end if;
			
				end if;

			else
				--codage T4
				if( bl_i = '1') then  --si c'est un appel de fonction 
					
					mtrans_shift <= '0';    -- pas de transfert multiple
					mtrans_loop_adr <= '0';
					blink <= '1';
					next_state <= RUN;


					if (dec2exe_full = '0' and operv = '1') then dec2exe_push <= '1'; --on envoie l'instruction PC+8-4 dans decExe s'il y a de la place
					else dec2exe_push <= '0';
					end if;

					
					if(dec2if_full = '0' and reg_pcv = '1') then dec2if_push <= '1'; --si dec2if pas pleine, on y rentre une nouvelle adresse
					else dec2if_push <= '0';
					end if;

					

					if (cond = '1') then --je dois brancher
						next_state <= LINK;
						--if2dec_pop <= '0'; -- j'attends d'aller vers branch  pour pop
						
					else
						if(if2dec_empty = '0') then if2dec_pop <= '1'; --si ifdec pas vide, on pop une nouvelle instruction à décoder
						else if2dec_pop <= '0';
						end if;

					end if;

				else
					--codage T5
					if(b_i = '1') then--branch_t = '1') then  -- si c'est un branchement autre que blink
					
						blink <= '0';
						mtrans_shift <= '0';    
						mtrans_loop_adr <= '0';

						
						next_state <= RUN;

						if (dec2exe_full = '0' and operv = '1') then dec2exe_push <= '1'; --on envoie l'instruction PC+8-4 dans decExe s'il y a de la place
						else dec2exe_push <= '0';
						end if;

						if(if2dec_empty = '0') then if2dec_pop <= '1'; --si ifdec pas vide, on pop une nouvelle instruction à décoder
						else if2dec_pop <= '0';
						end if;

						

						if (cond = '1') then  -- branchement pris
							next_state <= BRANCH;
							--dec2if_push <= '0'; -- pas de push pour pas avoir de conflit dans la valeur de pc 
						else
							if(dec2if_full = '0' and reg_pcv = '1') then dec2if_push <= '1'; --si dec2if pas pleine, on y rentre une nouvelle adresse
							else dec2if_push <= '0';
							end if;
						end if;
					else
						-- codage T6
						if (ldm_i = '1' or stm_i = '1') then -- c'est un transfert multiple
							
							blink <= '0';
							mtrans_shift <= '1';    
							mtrans_loop_adr <= '0';
							if2dec_pop <= '0'; -- Pas de pop de nouvelle instruction, il faut attendre le transfert de tous les registres
							
							next_state <= MTRANS ;

							if(dec2if_full = '0' and reg_pcv = '1') then dec2if_push <= '1'; --dans pc , @ instruction suivante
							else dec2if_push <= '0';
							end if;

							if (dec2exe_full = '0' and operv = '1') then dec2exe_push <= '1'; --decExe fait le calcul de l'@ dans la mémoire
							else dec2exe_push <= '0';
							end if;

						else --ni traitement de donné ni branchement ni accès mémoire
							--instruction rejetée, on reste dans RUN
							blink <= '0';
							mtrans_shift <= '0';    
							mtrans_loop_adr <= '0';
							dec2exe_push <= '0'; -- instruction rejetée , pas envoyé dans decExe

							next_state <= RUN ;
							
							if(if2dec_empty = '0') then if2dec_pop <= '1'; --si ifdec pas vide, on pop une nouvelle instruction à décoder
							else if2dec_pop <= '0';
							end if;

							if(dec2if_full = '0' and reg_pcv = '1') then dec2if_push <= '1'; --si dec2if pas pleine, on y rentre une nouvelle adresse
							else dec2if_push <= '0';
							end if;
						
						end if;
					end if;
				end if;
			end if;
		end if;
						
	WHEN LINK => -- ici, le branchement a été forcément pris
		next_state <= BRANCH ;
		
		debug_state <= X"3";
		
		blink <= '0';
		mtrans_shift <= '0';    
		mtrans_loop_adr <= '0';
		


		if(if2dec_empty = '0') then if2dec_pop <= '1'; -- je pop l'instruction courante
		else if2dec_pop <= '0';
		end if;

		if (dec2exe_full = '0' and operv = '1') then dec2exe_push <= '1'; -- on écrit dans PC PC+8+offset
		else dec2exe_push <= '0';
		end if;
		
		--dec2if_push <= '0'; --pas de push pour éviter les conflits

	
	WHEN BRANCH => -- quand j'arrive ici , le branchement a été pris forcément; toutes les instructions popés sont rejetées 
		debug_state <= X"4";
		blink <= '0';
		mtrans_shift <= '0';    
		mtrans_loop_adr <= '0';
		if2dec_pop <= '1'; -- je pop l'instruction
		dec2exe_push <= '0';
		--dec2if_push <= '0';
		--if(dec2if_full = '0' and reg_pcv = '1') then dec2if_push <= '1'; -- ensuite je fais pc+4
		--else dec2if_push <= '0';
		--end if;

		if(if2dec_empty = '0') then -- si pas vide 
			next_state <= BRANCH; 

			 -- mais je ne l'exécute pas 
		else 
			next_state <= FETCH ;
			
			if2dec_pop <= '0';

		end if;


	when MTRANS =>  -- mtrans_loop_adrquand il y a plusieurs registres à décoder
		debug_state <= X"5";
		if2dec_pop <= '0';     -- pas d'instruction à décoder
		dec2exe_push <= '0';   -- rien dans la fifo vers exe 
		blink <= '0';			-- pas d'appel de fonction
		mtrans_shift <= '0';    -- pas de transfert multiple
		mtrans_loop_adr <= '0';
		dec2if_push <= '0';
		if2dec_pop <= '0';

		next_state <= RUN ;

	end case;
end process;
dec_pop <= if2dec_pop;


end Behavior;
