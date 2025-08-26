`ifndef WAVE_GEN_IN_SEQUENCER
`define WAVE_GEN_IN_SEQUENCER

class wave_gen_in_sequencer extends uvm_sequencer#(wave_gen_in_transaction);
 
  `uvm_component_utils(wave_gen_in_sequencer)
 
  ///////////////////////////////////////////////////////////////////////////////
  //constructor
  ///////////////////////////////////////////////////////////////////////////////
  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction
   
endclass

`endif




