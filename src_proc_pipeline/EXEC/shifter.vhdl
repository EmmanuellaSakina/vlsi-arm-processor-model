LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY Shifter  IS
port (shift_lsl, shift_lsr, shift_asr, shift_ror, shift_rrx, cin: IN std_logic;
	vdd,vss: IN bit;
	shift_val: IN std_logic_vector(4 downto 0);
	din: IN std_logic_vector(31 downto 0);
	dout: OUT std_logic_vector(31 downto 0);
	cout: OUT std_logic);
END Shifter;

ARCHITECTURE shifting OF Shifter IS
SIGNAL shift:std_logic_vector(4 downto 0);
BEGIN	

shift <= shift_lsl & shift_lsr & shift_asr & shift_ror & shift_rrx;


process (shift)
variable shift_val_tmp: integer;
BEGIN

if(not(shift_val="UUUUU")) then
shift_val_tmp := to_integer(unsigned(shift_val)) ;
else shift_val_tmp :=0;
end if;
if (shift_val_tmp > 0) then
  if (shift = "10000") then           --LSL
	dout(31 downto shift_val_tmp) <= din((31-shift_val_tmp) downto 0);
	dout((shift_val_tmp-1) downto 0) <= (others=>'0');
	cout <= din(31-(shift_val_tmp-1));
  elsif (shift = "01000") then        --LSR
	dout((31-shift_val_tmp) downto 0) <= din(31 downto shift_val_tmp);
	dout(31 downto (31-(shift_val_tmp-1))) <= (others=>'0');
	cout <= din(shift_val_tmp-1);
  elsif (shift = "00100") then        --ASR
	dout((31-shift_val_tmp) downto 0) <= din(31 downto shift_val_tmp);
	dout(31 downto (31-(shift_val_tmp-1))) <= (others=>din(31));
	cout <= din(shift_val_tmp-1);
  elsif (shift = "00010") then        --ROR
	dout((31-shift_val_tmp) downto 0) <= din(31 downto shift_val_tmp);
	dout(31 downto (31-(shift_val_tmp-1))) <= din((shift_val_tmp-1) downto 0);
	cout <= din(shift_val_tmp-1);
  elsif (shift = "00001") then        --RRX
	dout(30 downto 0) <= din(31 downto 1);
	dout(31) <= cin;
	cout <= din(0);
  else
    dout <= din;
    cout <= '0';	
  end if;
else
  dout <= din;
  cout <= '0';  
end if; 
end process;	

END shifting;
