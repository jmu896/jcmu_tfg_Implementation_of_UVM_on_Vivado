class wave_gen_test4testing extends wave_gen_basic_test;
  `uvm_component_utils(wave_gen_test4testing)
    // OBSOLETO desde creación de CustomRandTest
  //  wave_gen_out_seq_set_ready seq_out;
    wave_gen_in_seq_first_test seq_in;
  function new(string name = "wave_gen_test4testing", uvm_component parent = null);
    super.new(name, parent);
  endfunction
 
  virtual function void build_phase(uvm_phase phase);
   
    // Crear y configurar secuencia test4testing
    wave_gen_config_test cfg = wave_gen_config_test::type_id::create("cfg");
    
  
   // cfg.use_random__reset = 0;
    cfg.use_random__len_PRI = 0;
    cfg.use_random__duration_wave = 0;
    cfg.use_random__type_wave = 0;
    //cfg.use_random__sRun = 0;
    cfg.use_random__f_signal = 0;
    //cfg.use_random__f_sample = 0;
    cfg.use_random__bandwidth = 0;
    cfg.use_random__f_ramp = 0;
    
    uvm_config_db#(wave_gen_config_test)::set(null, "", "seq_cfg", cfg);
    //seqin = 	wave_gen_in_basic_seq::type_id::create("seqin");
  //  seq_out = wave_gen_out_seq_set_ready::type_id::create("seq_out");
    seq_in = wave_gen_in_seq_first_test::type_id::create("seq_in");
    // Asignar secuencia a ejecutar
   // uvm_config_db#(uvm_sequence_base)::set(this, "", "seqout", seq_out); // debe tener la etiqueta del basic test
    uvm_config_db#(uvm_sequence_base)::set(this, "", "seqin", seq_in);
  
  //  uvm_config_db#(uvm_sequence_base)::set(this, "", "main_seqin", seq_in);
     
    super.build_phase(phase); // Ejecuta la parte heredada después para que el set se produzca antes del get
  endfunction
endclass