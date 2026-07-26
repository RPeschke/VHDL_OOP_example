library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

package serialize_pac is 

    procedure serialize(self : inout std_logic_vector; index:  inout integer; data_in : in std_logic_vector );
    procedure serialize(self : inout std_logic_vector; index:  inout integer; data_in : in std_logic );
    procedure serialize(self : inout std_logic_vector; index:  inout integer; data_in : in signed );
    procedure serialize(self : inout std_logic_vector; index:  inout integer; data_in : in unsigned );

    function len(data_in :std_logic_vector) return integer;
    function len(data_in :std_logic) return integer;
    function len(data_in : signed) return integer;
    function len(data_in : unsigned) return integer;


    procedure deserialize(self : in std_logic_vector; index:  inout integer; data_in : inout std_logic_vector );
    procedure deserialize(self : in std_logic_vector; index:  inout integer; data_in : inout std_logic );
    procedure deserialize(self : in std_logic_vector; index:  inout integer; data_in : inout signed );
    procedure deserialize(self : in std_logic_vector; index:  inout integer; data_in : inout unsigned );

end package;

package body serialize_pac is 


    procedure serialize(self : inout std_logic_vector; index:  inout integer; data_in : in std_logic_vector ) is 
    begin 
        for i in data_in'range loop 
            if i + index < self'length   then 
                self(i + index) := data_in(i);
            end if;
        end loop;
        index := index + data_in'length;
    end procedure;


    procedure serialize(self : inout std_logic_vector; index:  inout integer; data_in : in std_logic ) is 
    begin 
        self(index) := data_in;
        index := index + 1;
    end procedure;

    function len(data_in :std_logic_vector) return integer is 
    begin 
        return data_in'length;
    end function;

    procedure serialize(self : inout std_logic_vector; index:  inout integer; data_in : in signed ) is 
    begin 
        for i in data_in'range loop 
            if i + index < self'length   then 
                self(i + index) := data_in(i);
            end if;
        end loop;
        index := index + data_in'length;

    end procedure;
    procedure serialize(self : inout std_logic_vector; index:  inout integer; data_in : in unsigned ) is 
    begin 

        for i in data_in'range loop 
            if i + index < self'length   then 
                self(i + index) := data_in(i);
            end if;
        end loop;
        index := index + data_in'length;
    end procedure;


    function len(data_in :std_logic) return integer is 
    begin 
        return 1;
    end function;

    function len(data_in : signed) return integer is 
    begin 
        return data_in'length;
    end function;

    function len(data_in : unsigned) return integer is 
    begin 
        return data_in'length;
    end function;

    procedure deserialize(self : in std_logic_vector; index:  inout integer; data_in : inout std_logic_vector ) is 
    begin 
        for i in data_in'range loop 
            if i + index < self'length   then 
                data_in(i) := self(i + index);
            end if;
        end loop;
        index := index + data_in'length;

    end procedure;

    procedure deserialize(self : in std_logic_vector; index:  inout integer; data_in : inout std_logic ) is 
    begin

        data_in := self(index);
        index := index + 1;
    end procedure;

    procedure deserialize(self : in std_logic_vector; index:  inout integer; data_in : inout signed ) is 
    begin 
        for i in data_in'range loop 
            if i + index < self'length   then 
                data_in(i) := self(i + index);
            end if;
        end loop;
        index := index + data_in'length;

    end procedure;
    procedure deserialize(self : in std_logic_vector; index:  inout integer; data_in : inout unsigned ) is 
    begin 

        for i in data_in'range loop 
            if i + index < self'length   then 
                data_in(i) := self(i + index);
            end if;
        end loop;
        index := index + data_in'length;
    end procedure;

end package body;