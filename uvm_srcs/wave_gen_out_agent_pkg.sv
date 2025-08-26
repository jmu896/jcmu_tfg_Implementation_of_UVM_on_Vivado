`ifndef WAVE_GEN_OUT_AGENT_PKG
`define WAVE_GEN_OUT_AGENT_PKG

package wave_gen_out_agent_pkg;
 
   import uvm_pkg::*;
   `include "uvm_macros.svh"

   //////////////////////////////////////////////////////////
   // include Agent components : driver,monitor,sequencer
   /////////////////////////////////////////////////////////
  `include "wave_gen_defines.svh"
  `include "wave_gen_out_transaction.svh"
 // `include "wave_gen_out_sequencer.sv" // Quedan comentados en caso de necesitar un output al dut
 // `include "wave_gen_out_driver.sv"
  `include "wave_gen_out_monitor.svh"
  `include "wave_gen_out_agent.svh"

endpackage

`endif



