
library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

  use WORK.hit1d_pack.all;


  use work.axi_stream_s32_base.all;
  use work.axi_stream_32.all;

  use work.ram_32_pac.all;

  use work.registers_multi_cycle.all;
  use work.geometryConverter_full_register_pkg.all;

entity geometryConverter_full is
  port (
    clk               : in  std_logic;
    rst               : in  std_logic;

    reg               : in  register_t;

    s_KLMDIGITS       : in  KLMDIGIT_compact;

    m_geo_hit1d       : out hit1d     := hit1d_null;
    m_geo_hit1d_ready : in  std_logic := '0'

  );
end entity;

architecture rtl of geometryConverter_full is

  signal in_fifo_TX : axi_stream_32_m := axi_stream_32_m_null;
  signal in_fifo_RX : axi_stream_32_m := axi_stream_32_m_null;

  signal ram_slope  : ram_32_m_t := ram_32_m_t_null;
  signal ram_offset : ram_32_m_t := ram_32_m_t_null;

  signal i_reg           : sl_register_t                              := sl_register_t_default;
  signal layer_positions : x_t_a(layer_positions_reg_addresses'range) := (others => (others => '0'));

  signal hit1d_out_TX : axi_stream_32_m := axi_stream_32_m_null;

  signal i_digit_1d0 : KLMDIGIT_compact := KLMDIGIT_compact_null;


begin

  process (clk) is
    variable buff_in      : std_logic_vector(31 downto 0) := (others => '0');
    variable v_in_fifo_RX : axi_stream_32_m               := axi_stream_32_m_null;

    variable buff : std_logic_vector(31 downto 0) := (others => '0');

    variable v_hit1d_out : hit1d := hit1d_null;

    variable request_read_addra : std_logic_vector(addr_width - 1 downto 0);
    variable process_read_addra : std_logic_vector(addr_width - 1 downto 0);
    variable v_digit_1d         : KLMDIGIT_compact := KLMDIGIT_compact_null;

    variable v_in_fifo_TX   : axi_stream_32_s := axi_stream_32_s_null;
    variable v_hit1d_out_TX : axi_stream_32_m := axi_stream_32_m_null;
    variable v_ram_offset   : ram_32_m_t      := ram_32_m_t_null;
    variable v_ram_slope    : ram_32_m_t      := ram_32_m_t_null;

    variable v_reg_read : signed(DATA_WIDTH - 1 downto 0) := (others => '0');

    variable v_read_slope  : signed(DATA_WIDTH - 1 downto 0) := (others => '0');
    variable v_read_offset : signed(DATA_WIDTH - 1 downto 0) := (others => '0');

  begin
    if rising_edge(clk) then
      if rst = '1' then
        i_reg <= sl_register_t_default;
        layer_positions <= (others => (others => '0'));
        i_digit_1d0 <= KLMDIGIT_compact_null;
      else

        pull(v_ram_offset, ram_offset.s2m);
        pull(v_ram_slope, ram_slope.s2m);

        pull(v_in_fifo_TX, in_fifo_TX.m2s);
        pull(v_hit1d_out_TX, hit1d_out_TX.s2m);
        pull(i_reg, reg);
        pull(v_in_fifo_RX, in_fifo_RX.s2m);

        v_hit1d_out := hit1d_null;
        v_digit_1d := KLMDIGIT_compact_null;

        handle_register_updates(i_reg, layer_positions, v_reg_read, v_ram_slope, v_ram_offset);

        if s_KLMDIGITS.WEN = '1'
           and ready_to_send(v_in_fifo_RX)
        then
          buff_in := serialize(s_KLMDIGITS);
          send_data(v_in_fifo_RX, buff_in);
        end if;

        if isReceivingData(v_in_fifo_TX)
           and i_digit_1d0.WEN = '0'
        then
          read_data(v_in_fifo_TX, buff);
          v_digit_1d := KLMDIGITS_compact_deserialize(buff);
          i_digit_1d0 <= v_digit_1d;
          request_read_addra := convert_ram_addr(v_digit_1d);

          request_addr(v_ram_offset, request_read_addra);
          request_addr(v_ram_slope, request_read_addra);
        end if;

        process_read_addra := convert_ram_addr(i_digit_1d0);

        if i_digit_1d0.WEN = '1'
           and is_requested_addr(v_ram_offset, process_read_addra)
           and is_requested_addr(v_ram_slope, process_read_addra)
           and ready_to_send(v_hit1d_out_TX)
        then
          i_digit_1d0 <= KLMDIGIT_compact_null;
          v_hit1d_out := create_hit(i_digit_1d0);

          v_hit1d_out.x := layer_positions(to_integer(unsigned(i_digit_1d0.Layer)));
          v_read_slope := signed(v_ram_slope.s2m.doutb(v_read_slope'range));
          v_read_offset := signed(v_ram_offset.s2m.doutb(v_read_offset'range));

          v_hit1d_out.y := Channel_to_y(
            Channel  => i_digit_1d0.Channel,
            y_slope  => v_read_slope,
            y_offset => v_read_offset
          );

          send_data(v_hit1d_out_TX, hit1d_serialize(v_hit1d_out));

        end if;

        push(v_in_fifo_RX, in_fifo_RX.m2s);
        push(v_in_fifo_TX, in_fifo_TX.s2m);
        push(v_hit1d_out_TX, hit1d_out_TX.m2s);
        push(v_ram_offset, ram_offset.m2s);
        push(v_ram_slope, ram_slope.m2s);
      end if;
    end if;
  end process;

  hit1d_out_TX.s2m.ready <= m_geo_hit1d_ready;
  m_geo_hit1d            <= hit1d_deserialize(hit1d_out_TX.m2s.data) when hit1d_out_TX.m2s.valid = '1' else hit1d_null;

  in_fifo: entity work.axi_fifo_cl
    generic map (
      DATA_WIDTH => 32,
      DEPTH      => 100
    )
    port map (
      clk   => clk,
      rst   => rst,
      s_m2s => in_fifo_RX.m2s,
      s_s2m => in_fifo_RX.s2m,

      m_m2s => in_fifo_TX.m2s,
      m_s2m => in_fifo_TX.s2m

    );

  geo_parameter_slope: entity work.ram_32
    generic map (
      DATA => DATA_WIDTH,
      ADDR => addr_width
    )
    port map (
      -- Port A
      clk        => clk,
      s_data_m2s => ram_slope.m2s,
      s_data_s2m => ram_slope.s2m
    );

  geo_parameter_offset: entity work.ram_32
    generic map (
      DATA => DATA_WIDTH,
      ADDR => addr_width
    )
    port map (
      -- Port A
      clk        => clk,
      s_data_m2s => ram_offset.m2s,
      s_data_s2m => ram_offset.s2m
    );

end architecture;
