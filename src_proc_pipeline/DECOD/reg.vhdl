library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Reg is
	port(
	-- Write Port 1 prioritaire
		wdata1		: in Std_Logic_Vector(31 downto 0); -- donnée à écrire
		wadr1		: in Std_Logic_Vector(3 downto 0); --registre destination 
		wen1			: in Std_Logic; -- valant 1 ou 0 pour EXE 

	-- Write Port 2 non prioritaire
		wdata2		: in Std_Logic_Vector(31 downto 0);
		wadr2			: in Std_Logic_Vector(3 downto 0);
		wen2			: in Std_Logic; 

	-- Write CSPR Port
		wcry		: in Std_Logic; -- resultat à écrire 
		wzero		: in Std_Logic;
		wneg		: in Std_Logic;
		wovr		: in Std_Logic;
		cspr_wb		: in Std_Logic; -- si oui ou non je dois modifier le registre cspr
		
	-- Read Port 1 32 bits
		reg_rd1		: out Std_Logic_Vector(31 downto 0); 
		radr1		: in Std_Logic_Vector(3 downto 0);
		reg_v1		: out Std_Logic;

	-- Read Port 2 32 bits
		reg_rd2		: out Std_Logic_Vector(31 downto 0);
		radr2		: in Std_Logic_Vector(3 downto 0);
		reg_v2		: out Std_Logic;

	-- Read Port 3 32 bits
		reg_rd3		: out Std_Logic_Vector(31 downto 0);
		radr3		: in Std_Logic_Vector(3 downto 0);
		reg_v3		: out Std_Logic;

	-- read CSPR Port
		reg_cry		: out Std_Logic;
		reg_zero	: out Std_Logic;
		reg_neg		: out Std_Logic;
		reg_cznv	: out Std_Logic;
		reg_ovr		: out Std_Logic;
		reg_vv		: out Std_Logic;
		
	-- Invalidate Port 
		inval_adr1	: in Std_Logic_Vector(3 downto 0); 
		inval1		: in Std_Logic; -- invalidate port  pour res1

		inval_adr2	: in Std_Logic_Vector(3 downto 0);
		inval2		: in Std_Logic; -- invalidate port pour res2

		inval_czn	: in Std_Logic;
		inval_ovr	: in Std_Logic;

	-- PC
		reg_pc		: out Std_Logic_Vector(31 downto 0);
		reg_pcv		: out Std_Logic;
		inc_pc		: in Std_Logic;
	
	-- global interface
		ck			: in Std_Logic;
		reset_n		: in Std_Logic;
		vdd			: in bit;
		vss			: in bit);
end Reg;

architecture Behavior OF Reg is

	signal data_reg0, data_reg1, data_reg2, data_reg3, data_reg4, data_reg5, data_reg6, data_reg7, data_reg8, data_reg9, data_reg10,data_reg11, data_reg12, data_reg13, data_reg14, data_reg15 : Std_Logic_Vector(31 downto 0);
	signal reg_val : Std_Logic_Vector(15 downto 0) := (others => '0');
	
	signal reg_cry_sig,reg_zero_sig, reg_neg_sig, reg_cznv_sig, reg_vv_sig,reg_ovr_sig  : Std_Logic := '0';


	signal wen : std_logic_vector (1 downto 0) ;
	signal exe_w, mem_w : std_logic ;

	begin
	
		reg_pcv <= reg_val(15);
		reg_v1 <= reg_val(to_integer(unsigned(radr1))) when (not(radr1="UUUU")) else '1';
		reg_v2 <= reg_val(to_integer(unsigned(radr2))) when (not(radr2="UUUU")) else '1';
		reg_v3 <= reg_val(to_integer(unsigned(radr3))) when (not(radr3="UUUU"))else '1';
		reg_cry <= reg_cry_sig;
		reg_zero <= reg_zero_sig;
		reg_neg <= reg_neg_sig;
		reg_cznv <= reg_cznv_sig;
		reg_vv <= reg_vv_sig;
		reg_ovr <= reg_ovr_sig;
		reg_pc <= data_reg15;


		with radr1 select
			reg_rd1 <= data_reg0	when "0000",
			data_reg1	when "0001" ,
			data_reg2	when "0010" , 
			data_reg3	when "0011" ,
			data_reg4	when "0100" ,
			data_reg5	when "0101" ,
			data_reg6	when "0110" ,
			data_reg7	when "0111" ,
			data_reg8	when "1000" ,
			data_reg9	when "1001" ,
			data_reg10	when "1010" ,
			data_reg11	when "1011" ,
			data_reg12	when "1100" ,
			data_reg13	when "1101" ,
			data_reg14	when "1110" ,
			data_reg15	when "1111" ,
			x"00000000"	when others;

			with radr2 select
			reg_rd2 <= data_reg0	when "0000",
			data_reg1	when "0001" ,
			data_reg2	when "0010" , 
			data_reg3	when "0011" ,
			data_reg4	when "0100" ,
			data_reg5	when "0101" ,
			data_reg6	when "0110" ,
			data_reg7	when "0111" ,
			data_reg8	when "1000" ,
			data_reg9	when "1001" ,
			data_reg10	when "1010" ,
			data_reg11	when "1011" ,
			data_reg12	when "1100" ,
			data_reg13	when "1101" ,
			data_reg14	when "1110" ,
			data_reg15	when "1111" ,
			x"00000000"	when others;

			with radr3 select
			reg_rd3 <= data_reg0	when "0000",
			data_reg1	when "0001" ,
			data_reg2	when "0010" , 
			data_reg3	when "0011" ,
			data_reg4	when "0100" ,
			data_reg5	when "0101" ,
			data_reg6	when "0110" ,
			data_reg7	when "0111" ,
			data_reg8	when "1000" ,
			data_reg9	when "1001" ,
			data_reg10	when "1010" ,
			data_reg11	when "1011" ,
			data_reg12	when "1100" ,
			data_reg13	when "1101" ,
			data_reg14	when "1110" ,
			data_reg15	when "1111" ,
			x"00000000" when others;
				
		
	

	
	process(ck)
	variable indice : integer;
	begin

		if  (rising_edge (ck)) then
		if (reset_n = '0') then 
				--contenu des registres initialisé à 0
				data_reg0 <= x"00000000";
				data_reg1 <= x"00000000";
				data_reg2 <= x"00000000";
				data_reg3 <= x"00000000";
				data_reg4 <= x"00000000";
				data_reg5 <= x"00000000";
				data_reg6 <= x"00000000";
				data_reg7 <= x"00000000";
				data_reg8 <= x"00000000";
				data_reg9 <= x"00000000";
				data_reg10 <= x"00000000";
				data_reg11 <= x"00000000";
				data_reg12 <= x"00000000";
				data_reg13 <= x"00000000";
				data_reg14 <= x"00000000";

				--contenu de pc initialisé à 0
				data_reg15 <= x"00000000";

				--les bits de validité au début tous les registres sont valides 
				reg_val <= (others => '1'); 
				reg_cznv_sig <= '1';
				reg_vv_sig <= '1';
				

				

			else 
				

				--si un registre est identifié comme destination , l'invalider
				
				if (inval1 = '1') then
					if (not(inval_adr1="UUUU"))then 
					if reg_val(to_integer(unsigned(inval_adr1))) = '1'  then  reg_val(to_integer(unsigned(inval_adr1))) <= '0';
					end if;
					end if;
				end if;

				if (inval2 = '1') then
					if (not(inval_adr2="UUUU")) then
					if reg_val(to_integer(unsigned(inval_adr2))) = '1'  then  reg_val(to_integer(unsigned(inval_adr2))) <= '0';
					end if;
					end if;
				end if;

				

				--quand un résultat produit par exe ou mem est écrit dans un registre, ce dernier est validé
				-- on ne peut écrire dans un registre que si celui-ci est marqué comme invalide
				
				if (wen1 = '1') then 
					if (not(wadr1="UUUU")) then
					if reg_val(to_integer(unsigned(wadr1))) = '0' then -- le registre dans le quel je dois écrire est invalide 
						reg_val(to_integer(unsigned(wadr1))) <= '1'; --je le valide 
						

						--j'écris dedans 
						case wadr1 is 
							when "0000" => data_reg0 <= wdata1;
							when "0001" => data_reg1 <= wdata1;
							when "0010" => data_reg2 <= wdata1;
							when "0011" => data_reg3 <= wdata1;
							when "0100" => data_reg4 <= wdata1;
							when "0101" => data_reg5 <= wdata1;
							when "0110" => data_reg6 <= wdata1;
							when "0111" => data_reg7 <= wdata1;
							when "1000" => data_reg8 <= wdata1;
							when "1001" => data_reg9 <= wdata1;
							when "1010" => data_reg10 <= wdata1;
							when "1011" => data_reg11 <= wdata1;
							when "1100" => data_reg12 <= wdata1;
							when "1101" => data_reg13 <= wdata1;
							when "1110" => data_reg14 <= wdata1;
							when "1111" => data_reg15 <= wdata1;
							when others => null;
						end case;
					end if;
					end if;
				end if;

				if (wen2 = '1') then
					if (not(wadr2="UUUU")) then
					if reg_val(to_integer(unsigned(wadr2))) = '0' then -- le registre dans le quel je dois écrire est invalide 
						if(wadr1 /= wadr2 ) then 
							reg_val(to_integer(unsigned(wadr2))) <= '1'; --je le valide 

							--j'écris dedans 
							case wadr2 is 
								when "0000" => data_reg0 <= wdata1;
								when "0001" => data_reg1 <= wdata1;
								when "0010" => data_reg2 <= wdata1;
								when "0011" => data_reg3 <= wdata1;
								when "0100" => data_reg4 <= wdata1;
								when "0101" => data_reg5 <= wdata1;
								when "0110" => data_reg6 <= wdata1;
								when "0111" => data_reg7 <= wdata1;
								when "1000" => data_reg8 <= wdata1;
								when "1001" => data_reg9 <= wdata1;
								when "1010" => data_reg10 <= wdata1;
								when "1011" => data_reg11 <= wdata1;
								when "1100" => data_reg12 <= wdata1;
								when "1101" => data_reg13 <= wdata1;
								when "1110" => data_reg14 <= wdata1;
								when "1111" => data_reg15 <= wdata1;
								when others => null;
							end case;
						end if;
						end if;
					end if;
				end if;

				--lorsque j'ai validé pc, une fois que j'ai écris dedans et que inc-pc est à 1
				if(reg_val(15) = '1' and inc_pc= '1') then 
					data_reg15 <= std_logic_vector(unsigned(data_reg15)+4); --pc +4
				end if;

				-- si je dois modifier les flags et que je l'ai fait, cspr destination, invalider le registre

				if (inval_czn = '1' and reg_cznv_sig = '1') then 
					reg_cznv_sig <= '0';
				end if;

				if (inval_ovr = '1' and reg_vv_sig = '1') then 
					reg_vv_sig <= '0';
				end if;

				-- j'écris dans le registre cspr uniquement si il est invalidé, ensuite je le valide 
				if reg_cznv_sig = '0' then
					if inval_czn = '0' then --entre temps il n'a pas été identifié comme destination
						if (cspr_wb = '1') then 
							reg_cry_sig <= wcry;
							reg_zero_sig <= wzero ;
							reg_neg_sig <= wneg ;
							reg_cznv_sig <= '1';
						else
							reg_cznv_sig <= '0';
						end if;
					else
						reg_cznv_sig <= '0';
					end if;
				end if;

				if reg_vv_sig = '0' then 
					if (cspr_wb = '1') then 
						reg_ovr_sig <= wovr;
						reg_vv_sig <= '1';
					else
						reg_vv_sig <= '0';
					end if;
				end if;
			
				

				

				

				end if;	
				end if;	
			
		
	end process;
	
end Behavior;
