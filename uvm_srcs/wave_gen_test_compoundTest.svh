
class wave_gen_test_compoundTest extends uvm_test;
  ////////////////////////////////////////////////////////////////////
  //declaring component utils for the basic test-case 
  ////////////////////////////////////////////////////////////////////
  `uvm_component_utils(wave_gen_test_compoundTest)
 
    wave_gen_environment    env;
    
    
    wave_gen_config_test cfg1 = wave_gen_config_test::type_id::create("cfg_1");
    wave_gen_config_test cfg2 = wave_gen_config_test::type_id::create("cfg_2");
    wave_gen_config_test cfg3 = wave_gen_config_test::type_id::create("cfg_3");
    wave_gen_config_test cfg4 = wave_gen_config_test::type_id::create("cfg_4");  
    
    wave_gen_in_seq_customRandTest#("cfg_1") seq_in1;   
    wave_gen_in_seq_customRandTest#("cfg_2") seq_in2;
    wave_gen_in_seq_customRandTest#("cfg_3") seq_in3;
    wave_gen_in_seq_customRandTest#("cfg_4") seq_in4;
    
    wave_gen_clk_seq#("cfg_1") clk_seq1;
    wave_gen_clk_seq#("cfg_2") clk_seq2;
    wave_gen_clk_seq#("cfg_3") clk_seq3;
    wave_gen_clk_seq#("cfg_4") clk_seq4;
    
  ////////////////////////////////////////////////////////////////////
  // Method name : new
  // Decription: Constructor 
  ////////////////////////////////////////////////////////////////////
  function new(string name = "wave_gen_test_compoundTest",uvm_component parent=null);
    super.new(name,parent);
  endfunction : new
  ////////////////////////////////////////////////////////////////////
  // Method name : build_phase 
  // Decription: Construct the components and objects 
  ////////////////////////////////////////////////////////////////////
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        this.set_report_verbosity_level_hier(UVM_LOW); // LOW solo muestra info previa y posterior al test
                                                        // uso HIGH para debugging / detectar fallos  
    // crea configuraciones 
    // config de la primera secuencia  -- secuencia de barrido de chirps
    cfg1.test_mode=2;
	   cfg1.use_random.f_sample = 1;
	       cfg1.fixed.f_sample = 50e6;       
	   cfg1.use_random.len_PRI =1;
	       cfg1.fixed.len_PRI = 2048;
	   cfg1.use_random.duration_wave = 1;
	       cfg1.fixed.duration_wave = 512;   
	   cfg1.use_random.type_wave = 0;
	       cfg1.fixed.type_wave = 0;   
       cfg1.use_random.bandwidth = 1;
            cfg1.fixed.bandwidth = 1e6;   
       cfg1.use_random.f_signal = 1;
            cfg1.fixed.f_signal =250e3;   
       cfg1.use_random.t_ramp = 1;
            cfg1.fixed.t_ramp = 513;   
       cfg1.use_random.gain_percent = 1;
            cfg1.fixed.gain_percent = 100;   
       cfg1.use_random.vita_delay=1;
	       cfg1.fixed.vita_delay = 34;    
	   cfg1.use_random.reset_delay = 1;
	       cfg1.fixed.reset_delay = 256e3;   
	   cfg1.use_random.sRun_delay = 1;
	       cfg1.fixed.sRun_delay = 12800;   
	   cfg1.use_random.sRun_drop = 1;
	       cfg1.fixed.sRun_drop = 1;    
    
	
	       cfg1.sel.shared_sel = 0;
	
	   cfg1.sel.f_sample= 2;
	   cfg1.sel.len_PRI = 1;
	   cfg1.sel.bandwidth = 1; 
	   cfg1.sel.f_signal = 1;
	   cfg1.sel.t_ramp = 0;
	   cfg1.sel.gain_percent = 0;
	   cfg1.sel.reset_delay = 3;
	   cfg1.sel.sRun_delay = 2;
	   cfg1.sel.vita_delay = 2; 
	   cfg1.sel.sRun_drop = 2;
	   uvm_config_db#(wave_gen_config_test)::set(null, "", "cfg_1", cfg1);
	
//////////////////// test 2 -- secuencia de barrido de tonos
cfg2.test_mode=2;
        cfg2.use_random.f_sample = 1;
            cfg2.fixed.f_sample = 50e6;       
        cfg2.use_random.len_PRI =1;
            cfg2.fixed.len_PRI = 2048;
        cfg2.use_random.duration_wave = 1;
            cfg2.fixed.duration_wave = 512;   
        cfg2.use_random.type_wave = 0;
            cfg2.fixed.type_wave = 1;   
        cfg2.use_random.bandwidth = 1;
            cfg2.fixed.bandwidth = 1e6;   
        cfg2.use_random.f_signal = 1;
            cfg2.fixed.f_signal =250e3;   
        cfg2.use_random.t_ramp = 1;
            cfg2.fixed.t_ramp = 513;   
        cfg2.use_random.gain_percent = 1;
            cfg2.fixed.gain_percent = 100;   
        cfg2.use_random.vita_delay=1;
	        cfg2.fixed.vita_delay = 34;    
        cfg2.use_random.reset_delay = 1;
	        cfg2.fixed.reset_delay = 256e3;   
        cfg2.use_random.sRun_delay = 1;
	        cfg2.fixed.sRun_delay = 12800;   
        cfg2.use_random.sRun_drop = 1;
	        cfg2.fixed.sRun_drop = 1;    
    
	
	       cfg2.sel.shared_sel = 0;
	
	   cfg2.sel.f_sample= 2;
	   cfg2.sel.len_PRI = 1;
	   cfg2.sel.bandwidth = 1; 
	   cfg2.sel.f_signal = 1;
	   cfg2.sel.t_ramp = 0;
	   cfg2.sel.gain_percent = 0;
	   cfg2.sel.reset_delay = 3;
	   cfg2.sel.sRun_delay = 2;
	   cfg2.sel.vita_delay = 2; 
	   cfg2.sel.sRun_drop = 2;
uvm_config_db#(wave_gen_config_test)::set(null, "", "cfg_2", cfg2);
//////////////////// test 3 -- barrido de rampas
cfg3.test_mode=2;
        cfg3.use_random.f_sample = 1;
            cfg3.fixed.f_sample = 50e6;       
        cfg3.use_random.len_PRI =1;
            cfg3.fixed.len_PRI = 2048;
        cfg3.use_random.duration_wave = 1;
            cfg3.fixed.duration_wave = 512;   
        cfg3.use_random.type_wave = 0;
            cfg3.fixed.type_wave = 2;   
        cfg3.use_random.bandwidth = 1;
            cfg3.fixed.bandwidth = 1e6;   
        cfg3.use_random.f_signal = 1;
            cfg3.fixed.f_signal =250e3;   
        cfg3.use_random.t_ramp = 1;
            cfg3.fixed.t_ramp = 513;   
        cfg3.use_random.gain_percent = 1;
            cfg3.fixed.gain_percent = 100;   
        cfg3.use_random.vita_delay=1;
	        cfg3.fixed.vita_delay = 34;    
        cfg3.use_random.reset_delay = 1;
	        cfg3.fixed.reset_delay = 256e3;   
        cfg3.use_random.sRun_delay = 1;
	        cfg3.fixed.sRun_delay = 12800;   
        cfg3.use_random.sRun_drop = 1;
	        cfg3.fixed.sRun_drop = 1;    
    
	
	       cfg3.sel.shared_sel = 0;
	   
	   cfg3.sel.f_sample= 2;
	   cfg3.sel.len_PRI = 1;
	   cfg3.sel.bandwidth = 1; 
	   cfg3.sel.f_signal = 1;
	   cfg3.sel.t_ramp = 0;
	   cfg3.sel.gain_percent = 0;
	   cfg3.sel.reset_delay = 3;
	   cfg3.sel.sRun_delay = 2;
	   cfg3.sel.vita_delay = 2; 
	   cfg3.sel.sRun_drop = 2;
	   
uvm_config_db#(wave_gen_config_test)::set(null, "", "cfg_3", cfg3);
//////////////////// test 4 -- totalmente aleatorio
cfg4.test_mode=3;
        cfg4.use_random.f_sample = 1;
            cfg4.fixed.f_sample = 50e6;       
        cfg4.use_random.len_PRI =1;
            cfg4.fixed.len_PRI = 2048;
        cfg4.use_random.duration_wave = 1;
            cfg4.fixed.duration_wave = 512;   
        cfg4.use_random.type_wave = 1;
            cfg4.fixed.type_wave = 0;   
        cfg4.use_random.bandwidth = 1;
            cfg4.fixed.bandwidth = 1e6;   
        cfg4.use_random.f_signal = 1;
            cfg4.fixed.f_signal =250e3;   
        cfg4.use_random.t_ramp = 1;
            cfg4.fixed.t_ramp = 513;   
        cfg4.use_random.gain_percent = 1;
            cfg4.fixed.gain_percent = 100;   
        cfg4.use_random.vita_delay=1;
	        cfg4.fixed.vita_delay = 34;    
        cfg4.use_random.reset_delay = 1;
	        cfg4.fixed.reset_delay = 256e3;   
        cfg4.use_random.sRun_delay = 1;
	        cfg4.fixed.sRun_delay = 12800;   
        cfg4.use_random.sRun_drop = 1;
	        cfg4.fixed.sRun_drop = 1;    
    
	
	       cfg4.sel.shared_sel = 0;
	   
	   cfg4.sel.f_sample= 2;
	   cfg4.sel.len_PRI = 1;
	   cfg4.sel.bandwidth = 1; 
	   cfg4.sel.f_signal = 1;
	   cfg4.sel.t_ramp = 0;
	   cfg4.sel.gain_percent = 0;
	   cfg4.sel.reset_delay = 3;
	   cfg4.sel.sRun_delay = 2;
	   cfg4.sel.vita_delay = 2; 
	   cfg4.sel.sRun_drop = 2;
uvm_config_db#(wave_gen_config_test)::set(null, "", "cfg_4", cfg4);
    // crea instancias de secuencias 
    
    
    
    
    env = wave_gen_environment::type_id::create("env", this);
    
    clk_seq1 = wave_gen_clk_seq#("cfg_1")::type_id::create("clk_seq1");
    clk_seq2 = wave_gen_clk_seq#("cfg_2")::type_id::create("clk_seq2");
    clk_seq3 = wave_gen_clk_seq#("cfg_3")::type_id::create("clk_seq3");
    clk_seq4 = wave_gen_clk_seq#("cfg_4")::type_id::create("clk_seq4");
    
    seq_in1 = wave_gen_in_seq_customRandTest#("cfg_1")::type_id::create("seq_in1");
    seq_in2 = wave_gen_in_seq_customRandTest#("cfg_2")::type_id::create("seq_in2");
    seq_in3 = wave_gen_in_seq_customRandTest#("cfg_3")::type_id::create("seq_in3");
    seq_in4 = wave_gen_in_seq_customRandTest#("cfg_4")::type_id::create("seq_in4");
  endfunction : build_phase
  ////////////////////////////////////////////////////////////////////
  // Method name : run_phase 
  // Decription: Trigger the sequences to run 
  ////////////////////////////////////////////////////////////////////

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
     `uvm_info("CLK_DRV", "Inicia primera secuencia" , UVM_MEDIUM)
    fork 
        clk_seq1.start(env.wave_gen_clk_agnt.sequencer);
        seq_in1.start(env.wave_gen_in_agnt.sequencer); 
    join
    `uvm_info("CLK_DRV", "Inicia segunda secuencia" , UVM_MEDIUM)
    fork 
        clk_seq2.start(env.wave_gen_clk_agnt.sequencer);
        seq_in2.start(env.wave_gen_in_agnt.sequencer); 
    join
    `uvm_info("CLK_DRV", "Inicia tercera secuencia" , UVM_MEDIUM)
    fork 
        clk_seq3.start(env.wave_gen_clk_agnt.sequencer);
        seq_in3.start(env.wave_gen_in_agnt.sequencer); 
    join
    `uvm_info("CLK_DRV", "Inicia cuarta secuencia" , UVM_MEDIUM)
    fork 
        clk_seq4.start(env.wave_gen_clk_agnt.sequencer);
        seq_in4.start(env.wave_gen_in_agnt.sequencer); 
    join           
    phase.drop_objection(this);
  endtask : run_phase


endclass : wave_gen_test_compoundTest
