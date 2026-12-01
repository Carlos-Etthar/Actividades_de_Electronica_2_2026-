library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu is
    generic (
        W : natural := 16 
    );
    port (
        sel_fn : in  STD_LOGIC_VECTOR(3 downto 0);  
        A : in  STD_LOGIC_VECTOR(W-1 downto 0);
        B : in  STD_LOGIC_VECTOR(W-1 downto 0);
        Y : out STD_LOGIC_VECTOR(W-1 downto 0);
        Z : out STD_LOGIC
    );
end alu;

architecture Arquitectura of alu is
begin
    process(sel_fn, A, B)
        variable aux_Y : STD_LOGIC_VECTOR(W-1 downto 0);
        variable aux_Z : STD_LOGIC;
    begin
        aux_Y := (others => '0');
        aux_Z := '0';

        case sel_fn is
            when "0000" => 
                aux_Y := std_logic_vector(unsigned(A) + unsigned(B));
                
            when "0001" => 
                aux_Y := std_logic_vector(unsigned(A) - unsigned(B));

            when "0010" | "0011" => 
                aux_Y := std_logic_vector(shift_left(unsigned(A), to_integer(unsigned(B(3 downto 0)))));

            when "0100" | "0101" => 
                if signed(A) < signed(B) then
                    aux_Y := (0 => '1', others => '0'); 
                else
                    aux_Y := (others => '0');
                end if;

            when "0110" | "0111" => 
                if unsigned(A) < unsigned(B) then
                    aux_Y := (0 => '1', others => '0');
                else
                    aux_Y := (others => '0');
                end if;

            when "1000" | "1001" => 
                aux_Y := A xor B;

            when "1010" => 
                aux_Y := std_logic_vector(shift_right(unsigned(A), to_integer(unsigned(B))));

            when "1011" => 
                aux_Y := std_logic_vector(signed(A) sra to_integer(unsigned(B(3 downto 0))));

            when "1100" | "1101" => 
                aux_Y := A or B;

            when "1110" | "1111" => 
                aux_Y := A and B;

            when others =>
                aux_Y := (others => '0');
        end case;

        if aux_Y = (aux_Y'range => '0') then
            aux_Z := '1';
        else
            aux_Z := '0';
        end if;

        Y <= aux_Y;
        Z <= aux_Z;
        
    end process;
end Arquitectura;