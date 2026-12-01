library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use STD.textio.all;
use IEEE.std_logic_textio.all;

entity Testbench is
    generic (
        W : integer := 16
    );
end entity Testbench;

architecture simulacion of Testbench is
    -- Señales internas que conectan el testbench con la ALU
    signal s_A      : std_logic_vector(W-1 downto 0) := (others => '0');
    signal s_B      : std_logic_vector(W-1 downto 0) := (others => '0');
    signal s_sel_fn : std_logic_vector(3 downto 0)   := (others => '0');
    signal s_Y_alu  : std_logic_vector(W-1 downto 0);
    signal s_Z_alu  : std_logic;
begin

    -- Instancia de la ALU bajo prueba (definida en alu.vhd)
    UUT: entity work.alu
        generic map (
            W => W
        )
        port map (
            sel_fn => s_sel_fn,
            A      => s_A,
            B      => s_B,
            Y      => s_Y_alu,
            Z      => s_Z_alu
        );

    -- Proceso principal de estímulos y verificación
    testeo: process
        file vectores         : text open read_mode is "Vectores_7.txt";
        variable linea_actual   : line;
        variable v_A_leido      : std_logic_vector(W-1 downto 0);
        variable v_B_leido      : std_logic_vector(W-1 downto 0);
        variable v_sel_leido    : std_logic_vector(3 downto 0);
        variable v_Y_esperado   : std_logic_vector(W-1 downto 0);
        variable v_Z_esperado   : std_logic;
        variable numero_linea   : integer := 0;
        variable error_deteccion: boolean := false;
    begin
        wait for 20 ns;

        while not endfile(vectores) loop
            readline(vectores, linea_actual);
            numero_linea := numero_linea + 1;

            hread(linea_actual, v_sel_leido);
            hread(linea_actual, v_A_leido);
            hread(linea_actual, v_B_leido);
            hread(linea_actual, v_Y_esperado);
            read(linea_actual, v_Z_esperado);

            s_A      <= v_A_leido;
            s_B      <= v_B_leido;
            s_sel_fn <= v_sel_leido;

            wait for 10 ns;

            if (s_Y_alu /= v_Y_esperado) or (s_Z_alu /= v_Z_esperado) then
                error_deteccion := true;
                report "Error detectado" & LF &
                       "  - Fila : " & integer'image(numero_linea) & LF &
                       "  - Tiempo     : " & time'image(now) & LF &
                       "  - Esperado  (C)    -> Y = " & to_hstring(v_Y_esperado) & ", Z = " & std_logic'image(v_Z_esperado) & LF &
                       "  - Obtenido (ALU VHDL)  -> Y = " & to_hstring(s_Y_alu) & ", Z = " & std_logic'image(s_Z_alu)
                    severity error;
            end if;
        end loop;

        file_close(vectores);

        if not error_deteccion then
            report " Fin del testeo, no se encontraron errores. " severity note;
        else
            report " Fin del testeo, se encontraron errores. Ver registro. " severity warning;
        end if;

        wait;
    end process testeo;

end architecture simulacion;
