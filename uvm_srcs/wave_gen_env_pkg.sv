`ifndef WAVE_GEN_ENV_PKG
`define WAVE_GEN_ENV_PKG

package wave_gen_env_pkg;
   
   import uvm_pkg::*;
   `include "uvm_macros.svh"

   //////////////////////////////////////////////////////////
   // importing packages : agent,ref model, register ...
   /////////////////////////////////////////////////////////
   import wave_gen_in_agent_pkg::*;
   import wave_gen_out_agent_pkg::*;
   import wave_gen_clk_agent_pkg::*;

   //////////////////////////////////////////////////////////
   // include top env files 
   /////////////////////////////////////////////////////////
  `include "wave_gen_coverage.svh"
  `include "wave_gen_ref_model_transaction.svh" 
  `include "wave_gen_scoreboard.svh"
  `include "wave_gen_env.svh"
  `include "wave_gen_config_test.svh"
endpackage

`endif


