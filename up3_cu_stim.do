# ---------------------------------------------------------------
# HWE 8 stimulus and waves for up3_cu
# Put your usual project7 compile/vsim lines BEFORE this section,
# but simulate up3_cu as the top module (not up3_cu_tb), e.g.:
#   vsim -L altera_mf_ver work.up3_cu
# ---------------------------------------------------------------

# Waves: required signals
add wave -divider {Inputs}
add wave -radix binary   /up3_cu/CLK
add wave -radix binary   /up3_cu/RESET

add wave -divider {Buses and registers}
add wave -radix hex      /up3_cu/MAR
add wave -radix hex      /up3_cu/MDR_out
add wave -radix hex      /up3_cu/AC_out
add wave -radix hex      /up3_cu/opcode
add wave -radix hex      /up3_cu/value
add wave -radix hex      /up3_cu/PC
add wave -radix binary   /up3_cu/zflg
add wave -radix binary   /up3_cu/nflg

add wave -divider {Control}
add wave -radix unsigned /up3_cu/STATE
add wave -radix binary   /up3_cu/LOAD_AC
add wave -radix binary   /up3_cu/LOAD_IRU
add wave -radix binary   /up3_cu/LOAD_IRL
add wave -radix binary   /up3_cu/LOAD_PC
add wave -radix binary   /up3_cu/INCR_PC
add wave -radix binary   /up3_cu/STORE_MEM
add wave -radix binary   /up3_cu/FETCH

# Reset asserted at time 0, CLK held low
force -freeze /up3_cu/RESET 1
force -freeze /up3_cu/CLK 0
run 25 ns

# Release reset at 25 ns (CLK is low, well before the first rising edge)
force -freeze /up3_cu/RESET 0
run 25 ns

# Clock with a 100 ns period: rising edges at 50, 150, 250 ... ns
# 37 cycles covers the 36 edges of the program plus one extra
for {set i 0} {$i < 37} {incr i} {
    force -freeze /up3_cu/CLK 1
    run 50 ns
    force -freeze /up3_cu/CLK 0
    run 50 ns
}

wave zoom full
