############################################################
# crc32_constraints_genus.sdc
# Target: clk = 100 MHz (period 10ns)
# Process: gpdk045
# Tool: Genus 2015.20
# Unit: ns
############################################################

############################
# 1) CLOCK
############################

create_clock -name clk -period 10 [get_ports clk]

# Clock slew model
set_clock_transition 0.2 [get_clocks clk]

# Clock uncertainty (theo đề)
set_clock_uncertainty -setup 0.2 [get_clocks clk]
set_clock_uncertainty -hold  0.1 [get_clocks clk]

############################
# 2) IO TIMING
############################

# Loại clock và reset khỏi input collection
set IN_PORTS  [remove_from_collection [all_inputs]  [get_ports {clk rst_n}]]
set OUT_PORTS [all_outputs]

# Theo đề: input/output delay = 2.0ns
set_input_delay  2.0 -clock clk $IN_PORTS
set_output_delay 2.0 -clock clk $OUT_PORTS

############################
# 3) IO ELECTRICAL MODEL
############################

# Mô hình driver cho input (chọn cell tồn tại trong gpdk045)
set_driving_cell -lib_cell INVX1 $IN_PORTS

# Output load (giá trị lab hợp lý)
set_load 0.05 $OUT_PORTS

############################
# 4) DESIGN RULE CONSTRAINTS
############################

set_max_fanout 5  [current_design]
set_max_transition 1.2 [current_design]

# Có thể bật nếu muốn ràng buộc chặt hơn
# set_max_capacitance 0.2 [current_design]

############################
# 5) ASYNC RESET
############################

# reset async không cần timing
set_false_path -from [get_ports rst_n]

############################################################
# current_design crc32
############################################################