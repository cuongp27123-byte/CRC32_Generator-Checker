############################################################
# cnt_0_9_constraints_genus1520.sdc
# Target: clk = 100 MHz (period 10ns)
# Tool: Genus 2015.20
# Default assumption: time unit = ns
############################################################
# 1) CLOCK
create_clock -name clk -period 10 [get_ports clk]

# mô hình slew của clock 
set_clock_transition 0.2 [get_clocks clk]

# Uncertainty (jitter/skew margin)
set_clock_uncertainty 0.2 [get_clocks clk]

# 2) IO TIMING
# Tránh áp input_delay lên chính chân clock
set IN_PORTS  [remove_from_collection [all_inputs]  [get_ports clk]]
set OUT_PORTS [all_outputs]
# Nếu có reset async, nên loại reset khỏi I/O delay 
set IN_PORTS [remove_from_collection $IN_PORTS [get_ports reset_b]]

set_input_delay  0.3 -clock clk $IN_PORTS
set_output_delay 0.3 -clock clk $OUT_PORTS

############################
# 3) IO ELECTRICAL MODEL 
# Mô hình nguồn lái cho input: chọn 1 cell driver trong 
# thư viện  có INV_X1
set_driving_cell -lib_cell INVX1 $IN_PORTS

# Mô hình tải đầu ra (đơn vị phụ thuộc lib;  giá trị lab phổ biến)
set_load 0.05 $OUT_PORTS

# muốn mô hình input transition thay vì driving cell:
# set_input_transition 0.3 $IN_PORTS

# 4) DESIGN RULE CONSTRAINTS
set_max_fanout 5.000 [current_design]
set_max_transition 1.2 [current_design]

#thêm max capacitance để ràng buộc vật lý chặt hơn
# set_max_capacitance 0.2 [current_design]

# 5) ASYNC RESET (tuỳ chọn)
# Nếu reset là async, thường đặt false path để tránh timing violation vô nghĩa
set_false_path -from [get_ports reset_b]

# current_design counter_0_9_7seg