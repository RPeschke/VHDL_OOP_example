library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ram_32_pac.all;

package ram_32_view_pkg is

  view ram_32_master of ram_32_m_t is
    m2s : out;
    s2m : in;
  end view;

  alias ram_32_slave is ram_32_master'converse;

end package;


library ieee;
  use ieee.std_logic_1164.all;

  use ieee.numeric_std.all;
  use work.ram_32_pac.all;
  use work.ram_32_view_pkg.all;

entity ram_32_view is
  generic (
    DATA : integer := 16;
    ADDR : integer := 10
  );
  port (
    -- Port A
    clk    : in std_logic;
    s_data :    view ram_32_slave
  );

end entity;

architecture rtl of ram_32_view is
  signal addrb_out : std_logic_vector(ADDR - 1 downto 0) := (others => '0');
  signal doutb     : std_logic_vector(DATA - 1 downto 0) := (others => '0');
  signal ram_m     : ram_32_m_t                          := ram_32_m_t_null;
begin

  ram: entity work.bram_sdp_cc1
    generic map (
      DATA => DATA,
      ADDR => ADDR
    )
    port map (
      -- Port A
      clk       => clk,
      wea       => ram_m.m2s.wea,
      addra     => ram_m.m2s.addra(ADDR - 1 downto 0),
      dina      => ram_m.m2s.dina(DATA - 1 downto 0),
      -- Port B
      addrb     => ram_m.m2s.addrb(ADDR - 1 downto 0),
      addrb_out => addrb_out,
      doutb     => doutb
    );
  ram_m.s2m.addrb_out(addrb_out'range) <= addrb_out;
  ram_m.s2m.doutb(doutb'range)         <= doutb;

  ram_m.m2s  <= s_data.m2s;
  s_data.s2m <= ram_m.s2m;

end architecture;
