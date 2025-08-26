`ifndef WAVE_GEN_CLK_SEQUENCER
`define WAVE_GEN_CLK_SEQUENCER

class wave_gen_clk_sequencer extends uvm_sequencer#(wave_gen_clk_transaction);

	`uvm_component_utils(wave_gen_clk_sequencer)


	function new(string name, uvm_component parent);
		super.new(name,parent);
	endfunction
   
endclass

`endif