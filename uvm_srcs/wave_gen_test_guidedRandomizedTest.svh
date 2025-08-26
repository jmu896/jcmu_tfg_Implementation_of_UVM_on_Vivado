class wave_gen_test_guidedRandomizedTest extends wave_gen_basic_test;
  `uvm_component_utils(wave_gen_test_guidedRandomizedTest)
    // Test pensado para escoger un rango de funcionamiento para cada tipo de señal, tiempo de ciclo y pulso.
      // OBSOLETO desde creación de CustomRandTest
    wave_gen_in_seq_guidedRandomizedTest seq_in;
  function new(string name = "wave_gen_test_guidedRandomizedTest", uvm_component parent = null);
    super.new(name, parent);
  endfunction
 
  virtual function void build_phase(uvm_phase phase);
   
    // Crear y configurar secuencia test4testing
    wave_gen_config_test cfg = wave_gen_config_test::type_id::create("cfg");
    
  
   // cfg.use_random__reset = 0;
    cfg.use_random__len_PRI = 1;
    cfg.use_random__duration_wave = 1;
    cfg.use_random__type_wave = 1;
   // cfg.use_random__sRun = 0;
    cfg.use_random__bandwidth = 1;
    cfg.use_random__f_signal = 1;
    cfg.use_random__f_ramp = 1;
  //  cfg.use_random__f_sample = 0;
    
    cfg.bandwidth_sel = 0;
    cfg.f_signal_sel = 0;
    cfg.f_ramp_sel = 0;
    
    cfg.shared_freq = 0; // ignora anteriores set de freq
    cfg.shared_freq_sel = 0; // usa mismo selector
  
    cfg.lenPri_sel = 1; // 
  
    cfg.sRun_delay_sel = 2; // cuanto tarda en volver a subir sRun
    cfg.vtrigger_delay_sel = 2; //
    
    cfg.sRun_freq_sel = 3;
    
    
    uvm_config_db#(wave_gen_config_test)::set(null, "", "seq_cfg", cfg);
    seq_in = wave_gen_in_seq_guidedRandomizedTest::type_id::create("seq_in");
    // Asignar secuencia a ejecutar
    uvm_config_db#(uvm_sequence_base)::set(this, "", "seqin", seq_in);
  
  //  uvm_config_db#(uvm_sequence_base)::set(this, "", "main_seqin", seq_in);
     
    super.build_phase(phase); // Ejecuta la parte heredada después para que el set se produzca antes del get
  endfunction
endclass