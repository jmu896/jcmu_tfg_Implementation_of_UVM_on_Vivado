`ifndef WAVE_GEN_CLK_AGENT_PKG
`define WAVE_GEN_CLK_AGENT_PKG

package wave_gen_clk_agent_pkg;
 
   import uvm_pkg::*;
   `include "uvm_macros.svh"
    
   //////////////////////////////////////////////////////////
   // include Agent components : driver,sequencer
   /////////////////////////////////////////////////////////
 
  `include "wave_gen_clk_transaction.svh"
  `include "wave_gen_clk_sequencer.svh"
  `include "wave_gen_clk_driver.svh"
  `include "wave_gen_clk_agent.svh"
  
  

endpackage

`endif
