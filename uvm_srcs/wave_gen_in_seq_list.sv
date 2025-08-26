`ifndef WAVE_GEN_IN_SEQ_LIST 
`define WAVE_GEN_IN_SEQ_LIST

package wave_gen_in_seq_list;

 import uvm_pkg::*;
 `include "uvm_macros.svh"

 import wave_gen_in_agent_pkg::*;
 import wave_gen_env_pkg::*;

 //////////////////////////////////////////////////////////////////////////////
 // including wave_gen test list
 //////////////////////////////////////////////////////////////////////////////
 `include "wave_gen_config_test.svh"
 `include "wave_gen_in_basic_seq.svh"
 /*
 `include "wave_gen_in_seq_first_test.svh"
 `include "wave_gen_in_seq_lenTest.svh"
 `include "wave_gen_in_seq_freqSweepTest.svh"
 `include "wave_gen_in_seq_guidedRandomizedTest.svh"
 */
 `include "wave_gen_in_seq_customRandTest.svh"
endpackage

`endif
