`ifndef WAVE_GEN_IN_BASIC_SEQ 
`define WAVE_GEN_IN_BASIC_SEQ

class wave_gen_in_basic_seq#(string cfg_name) extends uvm_sequence#(wave_gen_in_transaction);
   
   wave_gen_in_transaction req;
   wave_gen_config_test cfg;
   virtual wave_gen_clk_interface clk_if;
   bit [63:0]       vita_counter=0;
   bit clk=0;
   shortint auxsel;
  ///////////////////////////////////////////////////////////////////////////////
  // Declaration of Sequence utils
  //////////////////////////////////////////////////////////////////////////////
  // `uvm_object_utils(wave_gen_in_basic_seq#(cfg_name)) // Al ser una clase generica, se duplicaría al declarar una secuencia que herede de esta
  ///////////////////////////////////////////////////////////////////////////////
  // Method name : new
  // Description : sequence constructor
  //////////////////////////////////////////////////////////////////////////////
  function new(string name = "wave_gen_in_basic_seq");
    super.new(name);
  endfunction
  bit config_loaded = 0;
  
  virtual task pre_body();
   if (!uvm_config_db#(virtual wave_gen_clk_interface)::get(null, "", "intf_clk", clk_if)) begin
        `uvm_fatal("SEQ", "No se pudo obtener intf_clk desde config_db")
    end
        void'(uvm_config_db#(wave_gen_config_test)::get(null,"",cfg_name,cfg));  
        if(cfg.test_mode==1) begin

			cfg.sel.len_PRI = cfg.sel.shared_sel;
			cfg.sel.bandwidth = cfg.sel.shared_sel;
			cfg.sel.f_signal = cfg.sel.shared_sel;
			cfg.sel.t_ramp = cfg.sel.shared_sel;
			cfg.sel.reset_delay = cfg.sel.shared_sel;
			cfg.sel.sRun_drop = cfg.sel.shared_sel;
			cfg.sel.vita_delay = cfg.sel.shared_sel+1; // impide casos que buscan error fuera de parametros asumidos como correctos
			cfg.sel.sRun_delay = cfg.sel.shared_sel+1;
			
        end else if(cfg.test_mode==3) begin
	// Todos los selectores quedan fuera de rango
		cfg.sel.len_PRI = 7;
		cfg.sel.gain_percent = 7;
		cfg.sel.f_sample= 7;
		
		cfg.sel.bandwidth = 7;
		cfg.sel.f_signal = 7;
		cfg.sel.t_ramp = 7;
		
		cfg.sel.vita_delay = 7;
		cfg.sel.reset_delay = 7;
		cfg.sel.sRun_delay = 7;
		cfg.sel.sRun_drop = 7;
	   end
       
  
    if(!(&cfg.use_random)) begin
        `uvm_info("PRE-SEQUENCE", $sformatf("Used at least one fixed value"), UVM_LOW)
        
        if(!cfg.use_random.len_PRI)begin
            `uvm_info("PRE-SEQUENCE", $sformatf("LenPRI fixed"), UVM_LOW)
            `uvm_info("PRE-SEQUENCE", $sformatf("Fixed to:%d samples",cfg.fixed.len_PRI), UVM_LOW)
        end
        if(!cfg.use_random.duration_wave)begin
            `uvm_info("PRE-SEQUENCE", $sformatf("duration_wave fixed"), UVM_LOW)
            `uvm_info("PRE-SEQUENCE", $sformatf("Fixed to:%d samples",cfg.fixed.duration_wave), UVM_LOW)
        end
        if(!cfg.use_random.type_wave) begin
            `uvm_info("PRE-SEQUENCE", $sformatf("type_wave fixed"), UVM_LOW)
            case(cfg.fixed.type_wave)
            0:`uvm_info("PRE-SEQUENCE", $sformatf("Fixed to chirp"), UVM_LOW)
            1:`uvm_info("PRE-SEQUENCE", $sformatf("Fixed to tone"), UVM_LOW)
            2:`uvm_info("PRE-SEQUENCE", $sformatf("Fixed to ramp"), UVM_LOW)
            endcase
        end
       
        if(!cfg.use_random.bandwidth)begin
            `uvm_info("PRE-SEQUENCE", $sformatf("bandwidth fixed to:%d Hz starting from 0Hz",cfg.fixed.bandwidth), UVM_LOW)
        end
        if(!cfg.use_random.f_signal)begin
            `uvm_info("PRE-SEQUENCE", $sformatf("f_tone fixed to:%d Hz",cfg.fixed.f_signal), UVM_LOW)
        end
        if(!cfg.use_random.t_ramp)begin
            `uvm_info("PRE-SEQUENCE", $sformatf("ramp_period fixed to:%d samples",cfg.fixed.t_ramp), UVM_LOW)

        end
        if(!cfg.use_random.vita_delay)begin
            `uvm_info("PRE-SEQUENCE", $sformatf("vita_delay fixed to:%d samples",cfg.fixed.vita_delay), UVM_LOW)

        end
        if(!cfg.use_random.reset_delay)begin
            `uvm_info("PRE-SEQUENCE", $sformatf("reset_delay fixed to:%d samples",cfg.fixed.reset_delay), UVM_LOW)
            
        end
        if(!cfg.use_random.sRun_delay)begin
            `uvm_info("PRE-SEQUENCE", $sformatf("sRun_delay fixed to:%d samples",cfg.fixed.sRun_delay), UVM_LOW)
        end
        if(!cfg.use_random.sRun_drop)begin
            `uvm_info("PRE-SEQUENCE", $sformatf("sRun_drop fixed to:%d samples",cfg.fixed.sRun_drop), UVM_LOW)
        end
		if(!cfg.use_random.f_sample)begin
            `uvm_info("PRE-SEQUENCE", $sformatf("f_sample fixed to:%d Hz",cfg.fixed.f_sample), UVM_LOW)
        end
        if(!cfg.use_random.gain_percent)begin
            `uvm_info("PRE-SEQUENCE", $sformatf("gain_percent fixed to:%d ",cfg.fixed.gain_percent), UVM_LOW)
        end
                  
    end else begin 
        `uvm_info("PRE-SEQUENCE", $sformatf("Every value is randomized"), UVM_LOW)
    end



    `uvm_info("PRE-SEQUENCE", $sformatf("Test mode:%d",cfg.test_mode ), UVM_LOW)
    if(cfg.test_mode==0) begin 
        `uvm_info("PRE-SEQUENCE", $sformatf("Every range selector is considerated separately"), UVM_LOW)
        `uvm_info("PRE-SEQUENCE", $sformatf("Config selected \n use_random:\n len_PRI=%d \n duration_wave=%d \n type_wave=%d \n bandwidth=%d \n f_signal=%d \n t_ramp=%d \n vita_delay=%d \n reset_delay=%d \n sRun_delay=%d \n sRun_drop=%d \n f_sample= %d",cfg.use_random.len_PRI,cfg.use_random.duration_wave,cfg.use_random.type_wave,cfg.use_random.bandwidth,cfg.use_random.f_signal,cfg.use_random.t_ramp,cfg.use_random.vita_delay,cfg.use_random.reset_delay,cfg.use_random.sRun_delay,cfg.use_random.sRun_drop,cfg.use_random.f_sample), UVM_LOW)
    end
    if(cfg.test_mode==1) begin 
        `uvm_info("PRE-SEQUENCE", $sformatf("Every range selector is overwritten to:%d",cfg.sel.shared_sel), UVM_LOW)
    end
    if(cfg.test_mode==2) begin 
        `uvm_info("PRE-SEQUENCE", $sformatf("Behaviour sweep, defined in sequence"), UVM_LOW)
    end
    if(cfg.test_mode==3) begin 
        `uvm_info("PRE-SEQUENCE", $sformatf("Every range is chosen randomly at each sRun negative edge"), UVM_LOW)
    end
    

  endtask // fin de prebody
  
    task activate_lenPRI_constraint(shortint sel);
      // Desactiva todas
        req.lenPri_shortest.constraint_mode(0);
        req.lenPri_short.constraint_mode(0);
        req.lenPri_med.constraint_mode(0);
		if(sel>2) begin randomize(auxsel) with {auxsel inside {[0:2]};}; 
        end else auxsel=sel;
      // Activa sólo la seleccionada
		case(auxsel)
			0: req.lenPri_shortest.constraint_mode(1);
			1: req.lenPri_short.constraint_mode(1);
			2: req.lenPri_med.constraint_mode(1);
			default:;
		endcase
    endtask

    task activate_f_signal_constraint(shortint sel);
      // Desactiva todas
		req.f_signal_fast.constraint_mode(0);
        req.f_signal_med.constraint_mode(0);
        req.f_signal_slow.constraint_mode(0);
		if(sel>2) begin randomize(auxsel) with {auxsel inside {[0:2]};}; 
        end else auxsel=sel;
      // Activa sólo la seleccionada
		case(auxsel)
			0: req.f_signal_fast.constraint_mode(1);
			1: req.f_signal_med.constraint_mode(1);
			2: req.f_signal_slow.constraint_mode(1);      
			default:; 
      endcase
    endtask
   
	task activate_bandwidth_constraint(shortint sel);
		// Desactiva todas
		req.bandwidth_fast.constraint_mode(0);
		req.bandwidth_med.constraint_mode(0);
		req.bandwidth_slow.constraint_mode(0);
		if(sel>2) begin randomize(auxsel) with {auxsel inside {[0:2]};}; 
        end else auxsel=sel;
      // Activa sólo la seleccionada
		case(auxsel)
			0: req.bandwidth_fast.constraint_mode(1);
			1: req.bandwidth_med.constraint_mode(1);
			2: req.bandwidth_slow.constraint_mode(1);
			default:;
		endcase
	endtask
    
	task activate_t_ramp_constraint(shortint sel);
      // Desactiva todas
		req.t_ramp_fast.constraint_mode(0);
		req.t_ramp_med.constraint_mode(0);
		req.t_ramp_slow.constraint_mode(0);
		if(sel>2) begin randomize(auxsel) with {auxsel inside {[0:2]};}; 
        end else auxsel=sel;
      // Activa sólo la seleccionada
		case(auxsel)
			0: req.t_ramp_fast.constraint_mode(1);
			1: req.t_ramp_med.constraint_mode(1);
			2: req.t_ramp_slow.constraint_mode(1);
			default:;
		endcase
    endtask
    
    task activate_gain_percent_constraint(shortint sel);
      // Desactiva todas
		req.low_gain.constraint_mode(0);
		req.mid_gain.constraint_mode(0);
		req.out_of_bounds_gain.constraint_mode(0);
		if(sel>2) begin randomize(auxsel) with {auxsel inside {[0:1]};};  // aleatoriamente no puede caer fuera de rango
        end else auxsel=sel;
      // Activa sólo la seleccionada
		case(auxsel)
			0: req.low_gain.constraint_mode(1);
			1: req.mid_gain.constraint_mode(1);
			2: req.out_of_bounds_gain.constraint_mode(1);
			default:;
		endcase
    endtask
    
    task activate_sync_freq_constraints(shortint sel);
		activate_f_signal_constraint(sel);
        activate_bandwidth_constraint(sel);
        activate_t_ramp_constraint(sel);
    endtask
 
endclass

`endif


