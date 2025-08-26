`ifndef WAVE_GEN_REF_MODEL_TRANSACTION 
`define WAVE_GEN_REF_MODEL_TRANSACTION

 
class wave_gen_ref_model_transaction extends uvm_sequence_item;
  //////////////////////////////////////////////////////////////////////////////
  // Necesario que exista como estructura para usar el modelo de referencia 
  //////////////////////////////////////////////////////////////////////////////
    logic signed [15:0] o_tdataI;
    logic signed [15:0] o_tdataQ;
    bit     o_tvalid;
    bit     system_ready;
    bit     [63:0] o_phase;
 
    bit 	reset;
    bit	    sClk;
    bit	    [63:0] vita_time;
    bit	    [63:0] vita_time_trigger;
    bit	    [31:0] len_PRI;
    bit	    [31:0] duration_wave;
    bit     [2:0] type_wave;
    bit	    sRun;
    bit     [31:0] f_signal;
    bit     [31:0] f_sample;
    bit     [31:0] bandwidth;
    bit     [31:0] t_ramp;
    bit     [7:0]  gain_percent;
  //////////////////////////////////////////////////////////////////////////////
  //Declaration of Utility and Field macros,
  //////////////////////////////////////////////////////////////////////////////
  `uvm_object_utils_begin(wave_gen_ref_model_transaction)
    `uvm_field_int(o_tdataI,UVM_ALL_ON)
    `uvm_field_int(o_tdataQ,UVM_ALL_ON)
    `uvm_field_int(o_tvalid,UVM_ALL_ON)
    `uvm_field_int(o_phase,UVM_ALL_ON)
    `uvm_field_int(system_ready,UVM_ALL_ON)
    
    
    `uvm_field_int(reset,UVM_ALL_ON)
    `uvm_field_int(sClk,UVM_ALL_ON)
    `uvm_field_int(vita_time,UVM_ALL_ON)
    `uvm_field_int(vita_time_trigger,UVM_ALL_ON)
    `uvm_field_int(len_PRI,UVM_ALL_ON)
    `uvm_field_int(duration_wave,UVM_ALL_ON)
    `uvm_field_int(type_wave,UVM_ALL_ON)
    `uvm_field_int(sRun,UVM_ALL_ON)
    `uvm_field_int(f_signal,UVM_ALL_ON)
    `uvm_field_int(f_sample,UVM_ALL_ON)
    `uvm_field_int(bandwidth,UVM_ALL_ON)
    `uvm_field_int(t_ramp,UVM_ALL_ON)
    `uvm_field_int(gain_percent,UVM_ALL_ON)
  `uvm_object_utils_end
  function new(string name = "wave_gen_ref_model_transaction");
    super.new(name);
  endfunction
endclass


`endif