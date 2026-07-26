library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
 
entity bram_sdp_cc1 is
generic (
    DATA     : integer := 16;
    ADDR     : integer := 10
);
port (
    -- Port A
    clk   : in  std_logic;
    wea    : in  std_logic;
    addra  : in  std_logic_vector(ADDR-1 downto 0) := (others => '0');
    dina   : in  std_logic_vector(DATA-1 downto 0) := (others => '0');
    -- Port B
    addrb     : in  std_logic_vector(ADDR-1 downto 0) := (others => '0');
    addrb_out : out  std_logic_vector(ADDR-1 downto 0) := (others => '0');
    doutb     : out std_logic_vector(DATA-1 downto 0) := (others => '0')
);
end entity;
 
architecture read_first of bram_sdp_cc1 is
    -- Shared memory
    type mem_type is array ( (2**ADDR)-1 downto 0 ) of std_logic_vector(DATA-1 downto 0);
    signal mem : mem_type := (others => (others => '0'));
begin
 
process(clk)
begin
    if(clk'event and clk='1') then
        if(wea='1') then
            mem(to_integer(unsigned(addra))) <= dina;
        end if;
        doutb <= mem(to_integer(unsigned(addrb)));
        addrb_out <= addrb;
    end if;
end process;
 
end architecture;