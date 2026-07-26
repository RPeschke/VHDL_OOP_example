library ieee;
use ieee.std_logic_1164.all;

  use ieee.numeric_std.all;

package ram_32_pac is 

    constant max_width_data : integer := 31;
    constant max_width_addr : integer := 15;
    type ram_32_m2s_t is record 
        wea    :   std_logic;
        addra  :   std_logic_vector(max_width_addr downto 0) ;
        dina   :   std_logic_vector(max_width_data downto 0) ;
        addrb  :   std_logic_vector(max_width_addr downto 0) ;
    end record;
    
    
    type ram_32_s2m_t is record 
        addrb_out :  std_logic_vector(max_width_addr downto 0); 
        doutb     :  std_logic_vector(max_width_data downto 0);
    end record;

    constant ram_32_m2s_t_null : ram_32_m2s_t := (
        wea    => '0',
        addra  => (others => '0'),
        dina   => (others => '0'),
        addrb  => (others => '0')
    );
    constant ram_32_s2m_t_null : ram_32_s2m_t := (
        addrb_out  => (others => '0'),
        doutb      => (others => '0')

    );
    
    type ram_32_m_t is record 
        m2s : ram_32_m2s_t;
        s2m : ram_32_s2m_t;
    end record;
    
    constant ram_32_m_t_null : ram_32_m_t := (
        m2s => ram_32_m2s_t_null,
        s2m => ram_32_s2m_t_null
    );

    
    procedure request_addr(  self : inout ram_32_m_t ;   read_addr : in  std_logic_vector ) ; 
    procedure read_data(  self : inout ram_32_m_t ;   data : inout std_logic_vector ) ; 
    procedure read_data(  self : inout ram_32_m_t ;   data : inout signed ) ; 
    procedure read_data(  self : inout ram_32_m_t ;   data : inout unsigned ) ; 
    procedure write_data(  self : inout ram_32_m_t ;  addr : in std_logic_vector ;  data : in std_logic_vector ) ; 
    function is_ready_to_write( self : ram_32_m_t) return boolean;
    function is_requested_addr(  self :  ram_32_m_t ;  addr :  std_logic_vector ) return boolean ; 
    procedure pull(    self : inout ram_32_m_t ;         s2m :    in  ram_32_s2m_t ) ; 
    procedure push(    self : inout ram_32_m_t ;  signal m2s :   out  ram_32_m2s_t ) ; 
    procedure push_v(  self : inout ram_32_m_t ;         m2s : inout  ram_32_m2s_t ) ; 




    type ram_32_m_t_a   IS ARRAY (NATURAL RANGE <>) OF  ram_32_m_t;
    type ram_32_s2m_t_a IS ARRAY (NATURAL RANGE <>) OF  ram_32_s2m_t;
    type ram_32_m2s_t_a IS ARRAY (NATURAL RANGE <>) OF  ram_32_m2s_t;

    procedure pull(  self : inout ram_32_m_t_a ;           s2m :  in  ram_32_s2m_t_a ) ; 
    procedure push(  self : inout ram_32_m_t_a ;    signal m2s : out  ram_32_m2s_t_a ) ; 

    procedure request_addr(  self : inout ram_32_m_t_a ;   read_addr : in  std_logic_vector ) ; 
    function is_requested_addr(  self :  ram_32_m_t_a ;  addr :  std_logic_vector ) return boolean ; 
    function is_ready_to_write_to_all( self : ram_32_m_t_a) return boolean;

end package;

package body  ram_32_pac is 
    procedure request_addr(  self : inout ram_32_m_t ;   read_addr : in  std_logic_vector )  is 
    begin 
        self.m2s.addrb(read_addr'range) := read_addr;
    end procedure;
    
    procedure read_data(  self : inout ram_32_m_t ;   data : inout std_logic_vector )  is 
    begin 
            data := self.s2m.doutb(data'range);
    end procedure; 
    
    procedure read_data(  self : inout ram_32_m_t ;   data : inout signed )  is 
    begin 
        data := signed(  self.s2m.doutb(data'range)  );
    end procedure;

    procedure read_data(  self : inout ram_32_m_t ;   data : inout unsigned ) is 
    begin 
        data := unsigned(  self.s2m.doutb(data'range)  );
    end procedure;

    procedure write_data(  self : inout ram_32_m_t ;  addr : in std_logic_vector ;  data : in std_logic_vector )  is 
    begin 
        self.m2s.wea := '1';
        self.m2s.addra(addr'range) := addr;
        self.m2s.dina(data'range)  := data;
    end procedure;
    function is_ready_to_write( self : ram_32_m_t) return boolean is 
    begin 
        return self.m2s.wea = '0';
    end function;

    function is_requested_addr(  self :  ram_32_m_t ;  addr :  std_logic_vector ) return boolean is 
    begin 
        return self.s2m.addrb_out(addr'range) = addr;
    end function; 

    procedure pull( self : inout ram_32_m_t ;    s2m : in ram_32_s2m_t ) is 
    begin 
        self.s2m := s2m;
        self.m2s.addra := (others => '0');
        self.m2s.wea   := '0';
        self.m2s.dina := (others => '0');
        
    end procedure;

    procedure push(  self : inout ram_32_m_t ; signal    m2s :out  ram_32_m2s_t )  is 
        variable  buff  :   ram_32_m2s_t;
    begin 
        push_v(self, buff);
        m2s <= buff;

    end procedure;

    procedure push_v(  self : inout ram_32_m_t ;         m2s : inout  ram_32_m2s_t ) is 
    begin 
        m2s := self.m2s;
    end procedure;


    procedure pull(  self : inout ram_32_m_t_a ;           s2m :  in  ram_32_s2m_t_a ) is 
    begin
                
        for i in self'range loop 
            pull(self(i), s2m(i));
        end loop;

    end procedure;

    procedure push(  self : inout ram_32_m_t_a ;    signal m2s : out  ram_32_m2s_t_a ) is 
     variable temp : ram_32_m2s_t := ram_32_m2s_t_null;
    begin 
        
        for i in self'range loop 
            push_v(self(i), temp);
            m2s(i) <= temp;
        end loop;

    end procedure;


    procedure request_addr(  self : inout ram_32_m_t_a ;   read_addr : in  std_logic_vector ) is 
    begin
        for i in self'range loop 
            request_addr(self(i), read_addr);
        end loop;
    end procedure;

    function is_requested_addr(  self :  ram_32_m_t_a ;  addr :  std_logic_vector ) return boolean is 
    begin 
        for i in self'range loop 
           if not  is_requested_addr(self(i), addr) then 
                return false;
           end if;
        end loop;
        return true;
    end function;

    function is_ready_to_write_to_all( self : ram_32_m_t_a) return boolean is 
    begin 
        for i in self'range loop 
          if not is_ready_to_write(self(i)) then 
            return false;
          end if;
        end loop;
        return true;
        
    end function;

end package body;



library ieee;
use ieee.std_logic_1164.all;

  use ieee.numeric_std.all;
  use work.ram_32_pac.all;


entity ram_32 is
generic (
    DATA     : integer := 16;
    ADDR     : integer := 10
);
port (
    -- Port A
    clk   : in  std_logic;
    s_data_m2s   : in  ram_32_m2s_t := ram_32_m2s_t_null;
    s_data_s2m   : out   ram_32_s2m_t := ram_32_s2m_t_null

);
end entity;

architecture rtl of ram_32 is
    signal addrb_out :   std_logic_vector(ADDR-1 downto 0) := (others => '0');
    signal doutb     :  std_logic_vector(DATA-1 downto 0) := (others => '0');
begin 

ram : entity work.bram_sdp_cc1 
generic map (
    DATA  => DATA,
    ADDR  => ADDR
) port map(
    -- Port A
    clk   => clk,
    wea   => s_data_m2s.wea,
    addra => s_data_m2s.addra(ADDR -1 downto 0 ),
    dina  => s_data_m2s.dina(DATA -1 downto 0 ),
    -- Port B
    addrb  => s_data_m2s.addrb(ADDR - 1 downto 0),
    addrb_out => addrb_out , 
    doutb     => doutb 
);
    s_data_s2m.addrb_out(addrb_out'range) <= addrb_out ;
    s_data_s2m.doutb(doutb'range) <= doutb;

end architecture;