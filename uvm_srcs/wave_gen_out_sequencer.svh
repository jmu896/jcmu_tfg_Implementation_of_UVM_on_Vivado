// No se usa, pero en caso de incluir un output sería necesario.
`ifndef WAVE_GEN_OUT_SEQUENCER
`define WAVE_GEN_OUT_SEQUENCER

class wave_gen_out_sequencer extends uvm_sequencer#(wave_gen_out_transaction);
 
  `uvm_component_utils(wave_gen_out_sequencer)
 
  ///////////////////////////////////////////////////////////////////////////////
  //constructor
  ///////////////////////////////////////////////////////////////////////////////
  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction
   
endclass

`endif




