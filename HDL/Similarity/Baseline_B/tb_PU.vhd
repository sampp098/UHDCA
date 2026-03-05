library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library work;
use work.HD_Package.ALL;

entity tb_PU is
end tb_PU;

architecture Behavioral of tb_PU is

    component PU
        generic (
            NBR_CLASS_NEXT_POW2 : natural;
            NBR_CLASS           : natural;
            VECTOR_WIDTH        : natural;
            SLICE_WIDTH         : natural;

            -- Precomputed widths (must match the PU entity you currently have)
            G_LOG2_NBR_CLASS_MINUS1            : natural;
            G_LOG2_VECTOR_WIDTH                : natural;
            G_LOG2_VECTOR_DIV_SLICE_MINUS1     : natural;
            G_LOG2_12_MINUS1                   : natural;
            G_LOG2_NBR_CLASS_NEXT_POW2_MINUS1  : natural;
            G_LOG2_NBR_CLASS_NEXT_POW2         : natural;
            G_LOG2_NBR_ADDRESS_MINUS1          : natural
        );
        port (
            clk  : in std_logic;
            rstn : in std_logic;

            PU_start_input  : in  std_logic;

            PU_predicted_class_idx_output : out std_logic_vector(G_LOG2_NBR_CLASS_MINUS1 - 1 downto 0);

            MEM_addr_slice          : in std_logic_vector(G_LOG2_VECTOR_DIV_SLICE_MINUS1 - 1 downto 0);
            simu_PU_query_idx_input : in std_logic_vector(G_LOG2_12_MINUS1 - 1 downto 0)
        );
    end component;

    -- Constantes
    constant CLK_PERIOD          : time := 2 ns;
    constant NBR_QUERY           : natural := 12;
    constant NBR_CLASS_NEXT_POW2 : natural := 32;
    constant NBR_CLASS           : natural := 22;
    constant VECTOR_WIDTH        : natural := 8192;
    constant SLICE_WIDTH         : natural := 32;

    -- Precomputed widths for this testbench instance
    -- NOTE: computed here with log2c is fine (TB is not Vivado BD-packaged IP);
    --       the important part is: PU ports/generics are explicit.
    constant C_LOG2_NBR_CLASS_MINUS1           : natural := log2c(NBR_CLASS - 1);
    constant C_LOG2_VECTOR_WIDTH               : natural := log2c(VECTOR_WIDTH);
    constant C_LOG2_VECTOR_DIV_SLICE_MINUS1    : natural := log2c(VECTOR_WIDTH / SLICE_WIDTH - 1);
    constant C_LOG2_12_MINUS1                  : natural := log2c(12 - 1);
    constant C_LOG2_NBR_CLASS_NEXT_POW2_MINUS1 : natural := log2c(NBR_CLASS_NEXT_POW2 - 1);
    constant C_LOG2_NBR_CLASS_NEXT_POW2        : natural := log2c(NBR_CLASS_NEXT_POW2);

    -- PU has NBR_ADDRESS as an internal constant (=34) in your current version,
    -- so the TB must provide the matching width explicitly:
    constant C_NBR_ADDRESS                     : natural := 34;
    constant C_LOG2_NBR_ADDRESS_MINUS1         : natural := log2c(C_NBR_ADDRESS - 1);

    -- Signaux internes
    signal clk            : std_logic := '0';
    signal rstn           : std_logic := '0';
    signal start          : std_logic := '0';
    signal prediction     : std_logic_vector(C_LOG2_NBR_CLASS_MINUS1 - 1 downto 0);

    signal simu_slice_idx : std_logic_vector(C_LOG2_VECTOR_DIV_SLICE_MINUS1 - 1 downto 0) := (others => '0');
    signal simu_query_idx : std_logic_vector(C_LOG2_12_MINUS1 - 1 downto 0) := (others => '0');

begin

    U0 : PU
        generic map(
            NBR_CLASS_NEXT_POW2 => NBR_CLASS_NEXT_POW2,
            NBR_CLASS           => NBR_CLASS,
            VECTOR_WIDTH        => VECTOR_WIDTH,
            SLICE_WIDTH         => SLICE_WIDTH,

            G_LOG2_NBR_CLASS_MINUS1            => C_LOG2_NBR_CLASS_MINUS1,
            G_LOG2_VECTOR_WIDTH                => C_LOG2_VECTOR_WIDTH,
            G_LOG2_VECTOR_DIV_SLICE_MINUS1     => C_LOG2_VECTOR_DIV_SLICE_MINUS1,
            G_LOG2_12_MINUS1                   => C_LOG2_12_MINUS1,
            G_LOG2_NBR_CLASS_NEXT_POW2_MINUS1  => C_LOG2_NBR_CLASS_NEXT_POW2_MINUS1,
            G_LOG2_NBR_CLASS_NEXT_POW2         => C_LOG2_NBR_CLASS_NEXT_POW2,
            G_LOG2_NBR_ADDRESS_MINUS1          => C_LOG2_NBR_ADDRESS_MINUS1
        )
        port map(
            clk  => clk,
            rstn => rstn,

            PU_start_input  => start,

            PU_predicted_class_idx_output => prediction,

            MEM_addr_slice          => simu_slice_idx,
            simu_PU_query_idx_input => simu_query_idx
        );

    -- Génération d'horloge
    clk_process : process
    begin
        while true loop
            clk <= '0';
            wait for CLK_PERIOD / 2;
            clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
    end process;

    -- Stimulis
    stim_proc : process
    begin
        -- Reset
        rstn          <= '0';
        start         <= '0';
        simu_slice_idx <= (others => '0');
        simu_query_idx <= (others => '0');
        wait for 0.5 ns;
        rstn <= '1';

        for i in 0 to NBR_QUERY - 1 loop
            wait for CLK_PERIOD;
            start <= '1';
            wait for CLK_PERIOD;
            start <= '0';

            simu_query_idx <= std_logic_vector(to_unsigned(i, simu_query_idx'length));

            for j in 0 to VECTOR_WIDTH / SLICE_WIDTH - 1 loop
                simu_slice_idx <= std_logic_vector(to_unsigned(j, simu_slice_idx'length));
                wait for CLK_PERIOD;
            end loop;

            wait for 5 ns;
        end loop;

        wait;
    end process;

end architecture;
