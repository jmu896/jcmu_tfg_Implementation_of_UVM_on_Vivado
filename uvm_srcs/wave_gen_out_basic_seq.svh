// No se usa en sistema final, pero en caso de incluir un parametro controlable en output sería necesario.
`ifndef WAVE_GEN_OUT_BASIC_SEQ 
`define WAVE_GEN_OUT_BASIC_SEQ

class wave_gen_out_basic_seq extends uvm_sequence#(wave_gen_out_transaction);
    wave_gen_config_test cfg;
  ///////////////////////////////////////////////////////////////////////////////
  // Declaration of Sequence utils
  //////////////////////////////////////////////////////////////////////////////
  `uvm_object_utils(wave_gen_out_basic_seq)
  
    
  ///////////////////////////////////////////////////////////////////////////////
  // Method name : new
  // Description : sequence constructor
  //////////////////////////////////////////////////////////////////////////////
  function new(string name = "wave_gen_out_basic_seq");
    super.new(name);
  endfunction
  //
  //    prebody: define si se aleatoriza o no 
  //
  //
bit config_loaded = 0;
virtual task pre_body();
    if (!config_loaded) begin
      void'(uvm_config_db#(wave_gen_config_test)::get(null, "", "seq_cfg", cfg));
      config_loaded = 1;
      // verifica que la lectura es correcta.
      //`uvm_info(get_type_name(), $sformatf(">> use_random = %0d", cfg.use_random__o_tready), UVM_LOW)
      //  `uvm_info(get_type_name(), $sformatf(">> get_full_name = %s", get_full_name()), UVM_LOW)
    end
  endtask
  
  
endclass

`endif


