`ifndef WAVE_GEN_IN_AGENT_PKG
`define WAVE_GEN_IN_AGENT_PKG

package wave_gen_in_agent_pkg;
 
   import uvm_pkg::*;
   `include "uvm_macros.svh"

   //////////////////////////////////////////////////////////
   // include Agent components : driver,monitor,sequencer
   /////////////////////////////////////////////////////////
 
  `include "wave_gen_in_transaction.svh"
  `include "wave_gen_in_sequencer.svh"
  `include "wave_gen_in_driver.svh"
  `include "wave_gen_in_monitor.svh"
  `include "wave_gen_in_agent.svh"

endpackage

`endif



