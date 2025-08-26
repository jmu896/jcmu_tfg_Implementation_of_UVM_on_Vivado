class wave_gen_test_customRandTest extends wave_gen_basic_test;
  `uvm_component_utils(wave_gen_test_customRandTest)
    // Test pensado para escoger un rango de funcionamiento para cada tipo de señal, tiempo de ciclo y pulso.
     
    wave_gen_in_seq_customRandTest#("cfg_t") seq_in;
  function new(string name = "wave_gen_test_customRandTest", uvm_component parent = null);
    super.new(name, parent);
  endfunction
 
  virtual function void build_phase(uvm_phase phase);
   
    wave_gen_config_test cfg = wave_gen_config_test::type_id::create("cfg");
    
	
	cfg.test_mode=2;
	//0: Usa selectores por separado 
	//1: Comparte selectores -- necesario escoger en sel.shared_sel -- son margenes cercanos
	//2: Barrido secuenciado -- cambia de comportamiento a 1/16, 1/4 y 1/2 del runtime [NO_OF_TRANSACTIONS] cambia rango del selector 
	//3: Aleat_total -- [TEST_OBJETIVO] -- aleatoriza selectores desde test ---
	
	// selecciona si se usan val fijos o valores aleatorios
	cfg.use_random.len_PRI =1;
	cfg.use_random.duration_wave = cfg.use_random.len_PRI; 
	cfg.use_random.type_wave = 1;
    cfg.use_random.bandwidth = 1;
    cfg.use_random.f_signal = 1;
    cfg.use_random.t_ramp = 1;
    cfg.use_random.gain_percent = 0;
    cfg.use_random.vita_delay=1;
	cfg.use_random.reset_delay = 1;
	cfg.use_random.sRun_delay = 1;
	cfg.use_random.sRun_drop = 1;
	
	cfg.use_random.f_sample = 1;
	
   
   // Asigna valores fijos -- tomado en cuenta si su respectivo cfg.use_random == 0
	cfg.fixed.f_sample = 100e6;
	
	cfg.fixed.len_PRI = 32000;
	cfg.fixed.duration_wave = 23828;
	
	cfg.fixed.type_wave =0;
	
	cfg.fixed.bandwidth = 8835524;
	cfg.fixed.f_signal =250e3;
	cfg.fixed.t_ramp = 513;
	cfg.fixed.gain_percent = 20;
	
	cfg.fixed.vita_delay = 34; // 34 es el minimo para que no falle la sincro de señal valid
	cfg.fixed.reset_delay = 256e3;
	cfg.fixed.sRun_delay = 12800;
	cfg.fixed.sRun_drop = 1; // 
	
	// Selectores
	
	cfg.sel.shared_sel = 0;
	
	cfg.sel.f_sample = 7;  // 0: [100MHz:80MHz] 1: [80MHz:50MHz] 2: [25MHz:80MHz] 3: [1MHz:25MHz]
	
	cfg.sel.len_PRI = 7;   // 0:[1000:2000] 1:[2000:12000] 2:[12000:32000]
	
	cfg.sel.bandwidth = 7; // 0: [25MHz:50MHz] 1: [10MHz:25MHz] 0: [1MHz:10MHz]
	cfg.sel.f_signal = 7;  // 0: [25MHz:50MHz] 1: [10MHz:25MHz] 0: [1MHz:10MHz]
	cfg.sel.t_ramp = 7;    // 0: [3:16] 1: [16:500] 0: [500:1000]
	
	cfg.sel.gain_percent = 7; // 0:[10:50] 1:[50:80] 2:[80:120]
	
	cfg.sel.reset_delay = 7;   //  0: [32768:65536] 1: [65536:262144] 2: [262144:1048576] 3: [1048576:4194304]
	cfg.sel.sRun_delay = 7;    //  0: [1024:2047] 1: [2048:8191] 2: [8192:32767] 3: [32768:262114]
	cfg.sel.vita_delay = 0;    //  0: [30:38] 1: [34:63] 2: [64:127] 3: [128:255]
	cfg.sel.sRun_drop = 0;     //  0: [4:12] 1: [8:40] 2: [40:60] 3: [60:80]
	
    this.set_report_verbosity_level_hier(UVM_HIGH); // LOW solo muestra info previa y posterior al test
                                                    // uso HIGH para debugging / detectar fallos                                                           
    
    uvm_config_db#(wave_gen_config_test)::set(null, "", "cfg_t", cfg);
    seq_in = wave_gen_in_seq_customRandTest#("cfg_t")::type_id::create("seq_in");
    // Asignar secuencia a ejecutar
    uvm_config_db#(uvm_sequence_base)::set(this, "", "seq_in", seq_in);
     
    super.build_phase(phase); // Ejecuta la parte heredada después para que el set se produzca antes del get
  endfunction
endclass