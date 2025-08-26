`ifndef WAVE_GEN_CLK_SEQ_LIST 
`define WAVE_GEN_CLK_SEQ_LIST

package wave_gen_clk_seq_list;

	import uvm_pkg::*;
	`include "uvm_macros.svh"

	import wave_gen_clk_agent_pkg::*;
	import wave_gen_env_pkg::*;

	//////////////////////////////////////////////////////////////////////////////
	// including wave_gen test list
	//////////////////////////////////////////////////////////////////////////////
	`include "wave_gen_defines.svh"
	`include "wave_gen_clk_sequence.svh"
endpackage

`endif
