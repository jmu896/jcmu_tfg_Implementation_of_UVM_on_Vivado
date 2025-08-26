
`ifndef WAVE_GEN_CLK_SEQ 
`define WAVE_GEN_CLK_SEQ

class wave_gen_clk_seq#(string cfg_name) extends uvm_sequence#(wave_gen_clk_transaction);

	wave_gen_clk_transaction req;
	virtual wave_gen_in_interface wave_gen_in_intf; // Para tener acceso a vita_time y a sRun
	wave_gen_config_test cfg;
	shortint auxsel;
	logic [63:0] n_wave[0:3]   = {50, `NO_OF_TRANSACTIONS/32, `NO_OF_TRANSACTIONS/8,`NO_OF_TRANSACTIONS/4};
	`uvm_object_utils(wave_gen_clk_seq#(cfg_name))


	function new(string name = "wave_gen_clk_seq");
		super.new(name);
	endfunction

	virtual task pre_body();
		if (!uvm_config_db#(virtual wave_gen_in_interface)::get(null, "", "intf_in", wave_gen_in_intf)) begin
			`uvm_fatal("SEQ", "No se pudo obtener intf_clk desde config_db")
		end
		void'(uvm_config_db#(wave_gen_config_test)::get(null,"",cfg_name,cfg));  // lee misma config
		
		if(cfg.test_mode==1) begin 
			cfg.sel.f_sample = cfg.sel.shared_sel;
		end else if(cfg.test_mode==3) begin
			cfg.sel.f_sample = 7;
		end
		
		// Muestro la configuración en basic seq para que salga al mismo tiempo
	endtask


	virtual task body();

		time period = 2us; // revisa cada 1us si puede cambiar la frec -- TOTALMENTE ARBITRARIO
		
		forever begin
		      
            if (cfg.test_done) begin
                `uvm_info("CLK", "Secuencia principal termina. Finalizando clk_seq...", UVM_MEDIUM)
                break; // Termina la secuencia
            end
            
            
			if(!wave_gen_in_intf.sRun) begin
				req = wave_gen_clk_transaction::type_id::create("req");
				start_item(req);

             
                if(!cfg.use_random.f_sample) begin
						req.freq_hz.rand_mode(0); // desactiva aleatorización
						req.t_ps.rand_mode(0);
						activate_freq_hz_constraint(-1); // desactiva constraints
						req.freq_hz=cfg.fixed.f_sample;
						req.t_ps= $floor( real'(1e12 /(cfg.fixed.f_sample*2))); // utilizará este valor para recalcular el reloj para un valor que sí permita simularlo correctamente
						//$display("req.freq_fixed %d \n req.t_ps %d",req.freq_hz,req.t_ps);
                end else begin
					
                    if(cfg.test_mode==2) begin
                        if(wave_gen_in_intf.vita_time<n_wave[1])begin
                            cfg.sel.f_sample=0;
                        end else if(wave_gen_in_intf.vita_time<n_wave[2]) begin
                            cfg.sel.f_sample=0;	
                        end else if(wave_gen_in_intf.vita_time<n_wave[3]) begin
                            cfg.sel.f_sample=1;
                        end else begin
                            cfg.sel.f_sample=2;	
                        end 
                    end
            
                    if(cfg.use_random.f_sample)
                        activate_freq_hz_constraint(cfg.sel.f_sample);
                        
                    assert(req.randomize());
                end
            
            
						//`uvm_info("CLK_SEQ", $sformatf("New freq = %0d Hz", req.freq_hz), UVM_MEDIUM)

            finish_item(req);
            // Espera antes de la próxima modificación
            #(period);
			end else begin  
				#(period/4);
			end  // end de intf_sRun 
		  
		end // end de forever

	
	
	endtask
	
	
	
	task activate_freq_hz_constraint(shortint sel);
      // Desactiva todas
	//	req.higher_freq.constraint_mode(0);
		req.high_freq.constraint_mode(0);
		req.mid_high_freq.constraint_mode(0);
		//req.mid_low_freq.constraint_mode(0);
		//req.low_freq.constraint_mode(0);
		if(sel>1) begin randomize(auxsel) with {auxsel inside {[0:1]};};
        end else auxsel=sel;
      // Activa sólo la seleccionada
		case(auxsel)
	//		0:	req.higher_freq.constraint_mode(1);
			0:	req.high_freq.constraint_mode(1);
			1:	req.mid_high_freq.constraint_mode(1);
			default:;
		endcase
    endtask


endclass

`endif