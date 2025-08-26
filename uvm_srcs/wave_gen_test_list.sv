`ifndef WAVE_GEN_TEST_LIST 
`define WAVE_GEN_TEST_LIST

package wave_gen_test_list;

 import uvm_pkg::*;
 `include "uvm_macros.svh"

 import wave_gen_env_pkg::*;
 import wave_gen_in_seq_list::*;
 //import wave_gen_out_seq_list::*;
 import wave_gen_clk_seq_list::*;
 
 //////////////////////////////////////////////////////////////////////////////
 // including wave_gen test list
 //////////////////////////////////////////////////////////////////////////////
 `include "wave_gen_config_test.svh"
 `include "wave_gen_basic_test.svh"
 //`include "wave_gen_test4testing.svh"
 //`include "wave_gen_test_lenTest.svh"
 //`include "wave_gen_test_freqSweepTest.svh"   
 //`include "wave_gen_test_guidedRandomizedTest.svh"
 `include "wave_gen_test_customRandTest.svh"
 `include "wave_gen_test_compoundTest.svh"
endpackage 

`endif





