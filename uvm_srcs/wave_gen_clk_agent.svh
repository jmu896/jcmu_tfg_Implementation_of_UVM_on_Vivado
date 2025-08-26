`ifndef WAVE_GEN_CLK_AGENT 
`define WAVE_GEN_CLK_AGENT

class wave_gen_clk_agent extends uvm_agent;

	wave_gen_clk_driver    driver;
	wave_gen_clk_sequencer sequencer;

	///////////////////////////////////////////////////////////////////////////////
	// Declaration of component utils 
	///////////////////////////////////////////////////////////////////////////////
	`uvm_component_utils(wave_gen_clk_agent)
	///////////////////////////////////////////////////////////////////////////////
	// Method name : new 
	// Description : constructor
	///////////////////////////////////////////////////////////////////////////////
	function new (string name, uvm_component parent);
	super.new(name, parent);
	endfunction : new
	///////////////////////////////////////////////////////////////////////////////
	// Method name : build-phase 
	// Description : construct the components such as.. driver,monitor,sequencer..etc
	///////////////////////////////////////////////////////////////////////////////
	function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	driver = wave_gen_clk_driver::type_id::create("driver", this);
	sequencer = wave_gen_clk_sequencer::type_id::create("sequencer", this);

	endfunction : build_phase
	///////////////////////////////////////////////////////////////////////////////
	// Method name : connect_phase 
	// Description : connect tlm ports ande exports (ex: analysis port/exports) 
	///////////////////////////////////////////////////////////////////////////////

	function void connect_phase(uvm_phase phase);
	  driver.seq_item_port.connect(sequencer.seq_item_export); // SQR -> DRV
	endfunction : connect_phase

endclass : wave_gen_clk_agent

`endif
