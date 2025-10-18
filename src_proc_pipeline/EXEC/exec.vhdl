library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity EXec is
	port(
	-- Decode interface synchro
			dec2exe_empty	: in Std_logic; -- si oui ou non il y a une instruction dans la fifo dec_exe
			exe_pop			: out Std_logic; -- si oui ou non on passe à l'instruction suivante

	-- Decode interface operands
			dec_op1			: in Std_Logic_Vector(31 downto 0); -- first alu input
			dec_op2			: in Std_Logic_Vector(31 downto 0); -- shifter input or second alu op
			dec_exe_dest	: in Std_Logic_Vector(3 downto 0); -- Rd destination
			dec_exe_wb		: in Std_Logic; -- Rd destination write back
			dec_flag_wb		: in Std_Logic; -- CSPR modifiy - modification des flags

	-- Decode to mem interface 
			dec_mem_data	: in Std_Logic_Vector(31 downto 0); -- data to MEM W (ecriture)
			dec_mem_dest	: in Std_Logic_Vector(3 downto 0); -- Destination MEM R (registre destination)
			dec_pre_index 	: in Std_logic;		          -- controle MUX 3 (Decode)

			dec_mem_lw		: in Std_Logic;		--lecture mot de mem
			dec_mem_lb		: in Std_Logic;		--lecture octet de mem
			dec_mem_sw		: in Std_Logic;		--ecriture mot dans mem
			dec_mem_sb		: in Std_Logic;		--ecriture octet dans mem

	-- Shifter command
			dec_shift_lsl	: in Std_Logic;			--decalage gauche
			dec_shift_lsr	: in Std_Logic;			--decalage droite
			dec_shift_asr	: in Std_Logic;			--decalage droite arithmetique
			dec_shift_ror	: in Std_Logic;			--rotation droite
			dec_shift_rrx	: in Std_Logic;			--rotation droite avec copie retenue
			dec_shift_val	: in Std_Logic_Vector(4 downto 0);	--nombre de decalage
			dec_cy			: in Std_Logic;			--retenue decalage

	-- Alu operand selection
			dec_comp_op1	: in Std_Logic;				--controle op1
			dec_comp_op2	: in Std_Logic;				--controle op2
			dec_alu_cy 		: in Std_Logic;			--retenue entrante alu

	-- Alu command
			dec_alu_cmd		: in Std_Logic_Vector(1 downto 0);	--type d'operation

	-- Exe bypass to decod
			exe_res			: out Std_Logic_Vector(31 downto 0);		--resultat d'execution

			exe_c				: out Std_Logic;			--retenue sortante alu
			exe_v				: out Std_Logic;			--depassement capacite alu (operation arithmetique signee)
			exe_n				: out Std_Logic;			--flag negatif alu
			exe_z				: out Std_Logic;			--flag zero alu

			exe_dest			: out Std_Logic_Vector(3 downto 0); -- Rd destination
			exe_wb			: out Std_Logic; -- Rd destination write back
			exe_flag_wb		: out Std_Logic; -- CSPR modifiy - modification des flags

	-- Mem interface
			exe_mem_adr		: out Std_Logic_Vector(31 downto 0); -- Alu res register - adresse mem
			exe_mem_data	: out Std_Logic_Vector(31 downto 0);	     --data mem
			exe_mem_dest	: out Std_Logic_Vector(3 downto 0);	     --registre dest

			exe_mem_lw		: out Std_Logic;		     --lecture mot de mem
			exe_mem_lb		: out Std_Logic;		     --lecture octet de mem
			exe_mem_sw		: out Std_Logic;		     --ecriture mot dans mem
			exe_mem_sb		: out Std_Logic;		     --ecriture octet dans mem

			exe2mem_empty	: out Std_logic;			     --fifo exe->mem vide ou pas		
			mem_pop			: in Std_logic;			     --fifo pop pour mem (store)

	-- global interface
			ck					: in Std_logic;		--horloge fifo
			reset_n			: in Std_logic;				--reset fifo
			vdd				: in bit;
			vss				: in bit);
end EXec;

----------------------------------------------------------------------

architecture Behavior OF EXec is

component shifter
	port(
		shift_lsl	: in Std_Logic;
		shift_lsr	: in Std_Logic;
		shift_asr	: in Std_Logic;
		shift_ror	: in Std_Logic;
		shift_rrx	: in Std_Logic;
		sh_val		: in Std_Logic_Vector(4 downto 0);

		din			: in Std_Logic_Vector(31 downto 0);
		cin			: in Std_Logic;

		dout			: out Std_Logic_Vector(31 downto 0);
		cout			: out Std_Logic;

		vdd			: in bit;
		vss			: in bit);
end component;

component alu
	port (
		op1			: in Std_Logic_Vector(31 downto 0);
		op2			: in Std_Logic_Vector(31 downto 0);
		cin			: in Std_Logic;
		
		cmd			: in Std_Logic_Vector(1 downto 0);
		
		res			: out Std_Logic_Vector(31 downto 0);
		cout			: out Std_Logic;
		z				: out Std_Logic;
		n				: out Std_Logic;
		v				: out Std_Logic;
		
		vdd			: in bit;
		vss			: in bit);
end component;

component fifo_72b
	port(
		din			: in std_logic_vector(71 downto 0);
		dout			: out std_logic_vector(71 downto 0);

		-- commands
		push			: in std_logic;
		pop			: in std_logic;

		-- flags
		full			: out std_logic;
		empty			: out std_logic;

		reset_n		: in std_logic;
		ck				: in std_logic;
		vdd			: in bit;
		vss			: in bit);
end component;


signal shift_c 	: std_logic;				--retenue shift
signal alu_c 		: std_logic;			--retenue alu

signal op2			: std_logic_vector(31 downto 0);	--deuxieme operande
signal op2_shift	: std_logic_vector(31 downto 0);		--resultat shift pour deuxieme operande
signal op1			: std_logic_vector(31 downto 0);	--premiere operande


signal alu_res		: std_logic_vector(31 downto 0);		--resultat alu
signal res_reg		: std_logic_vector(31 downto 0);		--resultat registre
signal mem_adr		: std_logic_vector(31 downto 0);		--adresse mem

signal exe_push 	: std_logic;					--push exe si non vide
signal exe2mem_full	: std_logic;					--fifo exe->mem full
signal mem_acces	: std_logic;					--acces memoire (lw,lb,sw,sb)

begin

--  Component instantiation.
	shifter_inst : entity work.shifter
	port map (			shift_lsl	=> dec_shift_lsl,
					shift_lsr	=> dec_shift_lsr,
					shift_asr	=> dec_shift_asr,
              				 shift_ror	=> dec_shift_ror,
					shift_rrx	=> dec_shift_rrx,
              				 shift_val		=> dec_shift_val,

					din			=> dec_op2,
					cin			=> dec_cy,

					dout			=> op2_shift,
               				cout			=> shift_c,
					vdd			=> vdd,
					vss			=> vss);

	alu_inst : entity work.alu
	port map (	op1		 => op1,
					op2		 => op2,
					cin		 => dec_alu_cy,

					cmd		 => dec_alu_cmd,

					res		 => alu_res,
					cout		 => alu_c,
					z			 => exe_z,
					n			 => exe_n,
					v			 => exe_v,

					vdd		 => vdd,
					vss		 => vss);

	exec2mem : entity work.fifo_72b
	port map (			din(71)	 => dec_mem_lw,
					din(70)	 => dec_mem_lb,
					din(69)	 => dec_mem_sw,
					din(68)	 => dec_mem_sb,

					din(67 downto 64) => dec_mem_dest,
					din(63 downto 32) => dec_mem_data,
					din(31 downto 0)	 => mem_adr,

					dout(71)	 => exe_mem_lw,
					dout(70)	 => exe_mem_lb,
					dout(69)	 => exe_mem_sw,
					dout(68)	 => exe_mem_sb,

					dout(67 downto 64) => exe_mem_dest,
					dout(63 downto 32) => exe_mem_data,
					dout(31 downto 0)	 => exe_mem_adr,

					push		 => exe_push,
					pop		 => mem_pop,

					empty		 => exe2mem_empty,
					full		 => exe2mem_full,

					reset_n	 => reset_n,
					ck			 => ck,
					vdd		 => vdd,
					vss		 => vss);


	process(dec2exe_empty,dec_comp_op1,dec_comp_op2,dec_pre_index,dec_mem_lw,dec_mem_lb,dec_mem_sw,dec_mem_sb,dec_flag_wb,mem_acces,exe2mem_full)
	begin
	
	-- synchro
	mem_adr <= X"00000000";
	mem_acces <= '0';
	exe_push <= '1';

	exe_pop	<= '0';

-- cout
	exe_c <= '0';

-- ALU opearandes

	op1 <=	X"00000000";

	op2 <=	X"00000000";

-- Loop dec

	exe_dest	<= "1111";
	exe_wb <= '1';
	exe_flag_wb <= '0';

	exe_res <= X"00000000";
	
	if(dec2exe_empty = '0') then
		--MUX 1 ALU
		if (dec_comp_op1 = '0') then op1 <= dec_op1;
		else op1 <= not(dec_op1);
		end if;
		
		--MUX 2 ALU	
        	if (dec_comp_op2 = '0') then op2 <= op2_shift ;
		else op2 <= not(op2_shift); 
		end if;
		
		--MUX 3
		if (dec_pre_index ='0') then mem_adr <= alu_res;
		else mem_adr <= dec_op1;
		end if;
		
		--Type d'instruction 
		if ((dec_mem_lw xor dec_mem_lb xor dec_mem_sw xor dec_mem_sb)='1') then mem_acces <= '1';
		end if;
		

	--Mise à jour des sorties
		-- CSPR register
		if(dec_flag_wb='1') then exe_c <= (alu_c  or shift_c);
		end if;

		--Resultat
		res_reg <= alu_res;
		exe_res <= alu_res;
		exe_wb <= dec_exe_wb; -- on va ecrire dans un registre
		exe_dest <= dec_exe_dest; -- registres de destination 
		
		if (mem_acces = '1') then 
			if (exe2mem_full = '0') then exe_pop <= '1'; --on a pris une instruction de decode
			else exe_push <= '0';	
			end if;							
		else	
			exe_pop <= '1'; 
		end if;
	end if;
	end process;
end Behavior;
