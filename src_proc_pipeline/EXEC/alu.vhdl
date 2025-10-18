library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity Alu is
	port ( op1 : in Std_Logic_Vector(31 downto 0);
		op2 : in Std_Logic_Vector(31 downto 0);
		cin : in Std_Logic;
		cmd : in Std_Logic_Vector(1 downto 0);
		res : out Std_Logic_Vector(31 downto 0);
		cout : out Std_Logic;
		z : out Std_Logic;
		n : out Std_Logic;
		v : out Std_Logic;
		vdd : in bit;
		vss : in bit);
end Alu;

architecture my_alu of Alu is




begin
	
	process(op1,op2,cin,cmd,vdd,vss)
	
	variable  resSig :  Std_Logic_Vector(31 downto 0):=x"00000000";
	variable coutSig: std_logic;
	variable zSig: std_logic;
	variable nSig: std_logic;
	variable vSig: std_logic;
	
	
	variable op1Var: UNSIGNED (31 downto 0);
	variable op2Var: UNSIGNED (31 downto 0);
	variable cinVar: UNSIGNED (31 downto 0); 
	variable resVar: UNSIGNED (31 downto 0);
	
	variable zTmp: std_logic;
	
	variable coutTmp: Std_Logic_vector (1 downto 0);
	
	begin
	op1Var := UNSIGNED(op1); 
	op2Var := UNSIGNED(op2); 
	cinVar := (31 downto 1 => '0', 0 => cin);
	
	resVar:=op1Var+op2Var+cinVar;
	
	resSig:= std_logic_vector(resVar);
	
	--nSig := resSig(31);
	
	vSig := (not(op1(31)) and not(op2(31)) and resSig(31)) or (op1(31) and op2(31) and not(resSig(31)));
	
	--for i in 0 to 29 loop
		--zTmp := resSig(i) or resSig(i+1);
		--zSig<=zTmp or resSig(i+2); 
	--end loop;
	
			
	coutTmp := op1(31) & op2(31);
	case coutTmp is
		when "00" => coutSig:= '0';
		when "11" => coutSig:= '1';
		when others => 
		if resSig(31)='0' then coutSig := '1';
		else coutSig := '0';
		end if;
	end case;
	case (cmd) is
		WHEN "00" => resSig := resSig;coutSig := coutSig;vSig := vSig;
		WHEN "01" => resSig := op1 and op2; coutSig:='0';vSig:= '0';
		WHEN "10" => resSig:= op1 or op2;coutSig:='0';vSig:= '0';
		WHEN "11" => resSig:= op1 xor op2;coutSig:='0';vSig := '0';
		WHEN others => NULL;
	end case;
	res<=resSig;
	cout<=coutSig;
	v<=vSig;
	n<=resSig(31);
	if (resSig = x"00000000") then z<='1';
	else z<='0';
	end if;
	end process;

	
end my_alu;



