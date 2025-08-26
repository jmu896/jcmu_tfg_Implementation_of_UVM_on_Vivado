// ESTE YA NO HACE FALTA
`ifndef WAVE_GEN_OUT_SEQ_LIST 
`define WAVE_GEN_OUT_SEQ_LIST

package wave_gen_out_seq_list;

 import uvm_pkg::*;
 `include "uvm_macros.svh"

 import wave_gen_out_agent_pkg::*;
 import wave_gen_env_pkg::*;

 //////////////////////////////////////////////////////////////////////////////
 // including wave_gen test list
 //////////////////////////////////////////////////////////////////////////////
 `include "wave_gen_config_test.svh"
 `include "wave_gen_defines.svh"
 //`include "wave_gen_out_basic_seq.svh" // No se usa realmente
 //`include "wave_gen_out_seq_set_ready.svh"
    
endpackage

`endif
