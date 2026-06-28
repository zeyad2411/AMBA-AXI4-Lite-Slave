# 1. Setup library and compile design files
vlib work
vlog AXI4_wrapper.v
vlog AXI4_tb.sv

# 2. Start simulation on the top-level TESTBENCH (with full visibility enabled)
quit -sim
vsim -voptargs="+acc" work.AXI4_tb

# 3. Clear any existing signals in the wave window
catch {noview wave}
view wave

# -------------------------------------------------------------------------
# 4. Add Global Signals
# -------------------------------------------------------------------------
add wave -divider "Global Signals"
add wave -position insertpoint sim:/AXI4_tb/DUT/ACLK_W
add wave -position insertpoint sim:/AXI4_tb/DUT/ARESETN_W

# -------------------------------------------------------------------------
# 5. Group: Read Channels (Address & Data)
# -------------------------------------------------------------------------
add wave -group "Read_signals" \
sim:/AXI4_tb/DUT/ARADDR_W \
sim:/AXI4_tb/DUT/ARVALID_W \
sim:/AXI4_tb/DUT/RREADY_W \
sim:/AXI4_tb/DUT/ARREADY_W \
sim:/AXI4_tb/DUT/RVALID_W \
sim:/AXI4_tb/DUT/RRESP_W \
sim:/AXI4_tb/DUT/RDATA_W

# -------------------------------------------------------------------------
# 6. Group: Write Channels (Address, Data & Response)
# -------------------------------------------------------------------------
add wave -group "Write_signals" \
sim:/AXI4_tb/DUT/AWADDR_W \
sim:/AXI4_tb/DUT/AWVALID_W \
sim:/AXI4_tb/DUT/WDATA_W \
sim:/AXI4_tb/DUT/WVALID_W \
sim:/AXI4_tb/DUT/WSTRB_W \
sim:/AXI4_tb/DUT/BREADY_W \
sim:/AXI4_tb/DUT/AWREADY_W \
sim:/AXI4_tb/DUT/WREADY_W \
sim:/AXI4_tb/DUT/BRESP_W \
sim:/AXI4_tb/DUT/BVALID_W

# -------------------------------------------------------------------------
# 7. Group: Internal Wrapper Interconnects (FSMs <-> Register File)
# -------------------------------------------------------------------------
add wave -group "Internal_Interconnects" \
sim:/AXI4_tb/DUT/araddr_to_rf \
sim:/AXI4_tb/DUT/ready_to_read \
sim:/AXI4_tb/DUT/rdata_from_rf \
sim:/AXI4_tb/DUT/rresp_from_rf \
sim:/AXI4_tb/DUT/awaddr_to_rf \
sim:/AXI4_tb/DUT/wdata_to_rf \
sim:/AXI4_tb/DUT/wstrb_to_rf \
sim:/AXI4_tb/DUT/ready_to_write \
sim:/AXI4_tb/DUT/bresp_from_rf

# -------------------------------------------------------------------------
# 8. Group: Testbench Monitoring Registers
# -------------------------------------------------------------------------
add wave -group "TB_Latches" \
sim:/AXI4_tb/latched_bresp \
sim:/AXI4_tb/latched_rdata \
sim:/AXI4_tb/latched_rresp

# 9. Run the simulation
run -all