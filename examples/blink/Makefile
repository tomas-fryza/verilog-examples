# ======================================================
# OSS CAD Suite: https://github.com/YosysHQ/oss-cad-suite-build
#   - verilator (Verilog/SystemVerilog simulator)
#   - iverilog (Verilog compilation system)
#   - GTK Wave (wave viewer)
#   - Surfer (waveform viewer)
#   - Yosys (RTL synthesis with extensive Verilog 2005 support)
#   - Amaranth (Python toolbox for building complex digital hardware)
#   - nextpnr (portable FPGA place and route tool)
#   - openFPGALoader (universal utility for programming FPGA)
#   - icesprog (iCESugar FPGA board programmer)
#   - ...
# ======================================================

TOP = blink

# Synthesizable file(s)
SRC = blink.v

# Testbench file(s)
TB  = blink_tb.v

# Select the target board with BOARD=icebreaker (default) or BOARD=tangnano9k
BOARD ?= tangnano9k
BUILD_DIR = build/$(BOARD)

# Default target
all: sim

# Lint (static code analysis), compile, and run simulation
sim: lint
	iverilog -Wall -g2012 -o sim.vvp $(SRC) $(TB)
	vvp sim.vvp

lint:
	verilator --lint-only -Wno-fatal $(SRC) $(TB)

# Board-specific FPGA build flow
ifeq ($(BOARD),icebreaker)
CONSTRAINTS = icebreaker.pcf
BITSTREAM = $(BUILD_DIR)/top.bin

$(BUILD_DIR)/top.json: $(SRC) | $(BUILD_DIR)
	yosys -q -p "read_verilog -sv $(SRC); synth_ice40 -top $(TOP) -json $@"

$(BUILD_DIR)/top.asc: $(BUILD_DIR)/top.json $(CONSTRAINTS)
	nextpnr-ice40 \
		--up5k \
		--package sg48 \
		--json $< \
		--pcf $(CONSTRAINTS) \
		--asc $@

$(BITSTREAM): $(BUILD_DIR)/top.asc
	icepack $< $@

PROGRAMMER_ARGS = -b ice40_generic -f
else ifeq ($(BOARD),tangnano9k)
CONSTRAINTS = tangnano9k.cst
BITSTREAM = $(BUILD_DIR)/top.fs

$(BUILD_DIR)/top.json: $(SRC) | $(BUILD_DIR)
	yosys -q -p "read_verilog -sv $(SRC); synth_gowin -top $(TOP) -json $@"

$(BUILD_DIR)/top_pnr.json: $(BUILD_DIR)/top.json $(CONSTRAINTS)
	nextpnr-himbaechel \
		--json $< \
		--device GW1NR-LV9QN88PC6/I5 \
		--vopt family=GW1N-9C \
		--vopt cst=$(CONSTRAINTS) \
		--write $@

$(BITSTREAM): $(BUILD_DIR)/top_pnr.json
	gowin_pack -d GW1N-9C -o $@ $<

PROGRAMMER_ARGS = -b tangnano9k -f
else
$(error Unsupported BOARD '$(BOARD)'. Choose icebreaker or tangnano9k.)
endif

$(BUILD_DIR):
	mkdir -p $@

# Build and program the selected board:
#   make compile BOARD=icebreaker
#   make download BOARD=tangnano9k
#   make compile BOARD=tangnano9k SRC=blink.sv
compile: $(BITSTREAM)

download: $(BITSTREAM)
	openFPGALoader $(PROGRAMMER_ARGS) $<

# Schematics
schematic: rtl_schematic.pdf gate_schematic.pdf

# RTL schematic
rtl_schematic.pdf: $(SRC)
	yosys -p "read_verilog -sv $(SRC); hierarchy; show -format pdf -prefix rtl_schematic"

# Gate-level schematic (after synthesis)
gate_schematic.pdf: $(BUILD_DIR)/top.json
	yosys -p "read_json $<; show -format pdf -prefix gate_schematic"

# Clean generated files
clean:
	rm -f *.vvp *.vcd timing.rpt \
		*.dot gate_schematic.pdf rtl_schematic.pdf
	rm -f build/icebreaker/top.json build/icebreaker/top.asc build/icebreaker/top.bin \
		build/tangnano9k/top.json build/tangnano9k/top_pnr.json build/tangnano9k/top.fs
	if [ -d build/icebreaker ]; then rmdir build/icebreaker; fi
	if [ -d build/tangnano9k ]; then rmdir build/tangnano9k; fi
	if [ -d build ]; then rmdir build; fi

.PHONY: all sim lint compile download clean
