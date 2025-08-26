class wave_gen_in_seq_customRandTest#(string cfg_name) extends wave_gen_in_basic_seq#(cfg_name);
  `uvm_object_utils(wave_gen_in_seq_customRandTest#(cfg_name))
    
  function new(string name = "wave_gen_in_seq_customRandTest");
    super.new(name);
  endfunction
logic [63:0] n_wave[0:3]   = {50, `NO_OF_TRANSACTIONS/32, `NO_OF_TRANSACTIONS/8,`NO_OF_TRANSACTIONS/4}; // Posible utilizarlo para cambiar constraints en runtime
//logic [63:0] n_wave[0:3] = {50, 100, 200, 300}; // 1/16 1/4 y 1/2 del test pero el vita counter solo sube a flanco positivo de reloj
logic [63:0] lastTrigger = 0;
logic [63:0] prev_sRun_counter = 0; // el primer run sincronizado con drop reset
logic [63:0] prev_reset_counter = n_wave[0];

logic [31:0] prev_f_signal;
logic [31:0] prev_bandwidth;
logic [31:0] prev_t_ramp;
logic [31:0] prev_lenPRI;
logic [31:0] prev_duration_wave;
logic [2:0] prev_type_wave;          
logic [7:0] prev_gain_percent;                    
logic prev_reset;
logic prev_sRun;


// Almacena todos los datos restantes para volverlos a conducir en flanco negativo del reloj

logic [31:0] reset_delay=n_wave[0]+20;
logic [15:0] sRun_delay = n_wave[0]-1; // Valor por defecto antes de aleatorizar.

logic [7:0] sRun_delay_cont; // contador para mantener a 0, sincroniza el cambio de entradas
logic [7:0] sRun_drop;      // mantiene a 0 sRun durante sRun_drop ciclos
logic [15:0] vita_delay;    // respecto del vita_time actual

shortint aux_sel;

virtual task body();        
      for(int i=0;i<=`NO_OF_TRANSACTIONS;i++) begin 

      req = wave_gen_in_transaction::type_id::create("req");
     
      clk=~clk;
      req.sClk=clk;
      // No randomizados
      
      if(clk) 
        vita_counter=vita_counter+1; // solo actualiza a flanco positivo de reloj        
      req.vita_time=vita_counter;  // se crea un req por item de la secuencia, por lo que se necesita guardar el valor previo aparte
      
      if(clk_if.freq_hz != 0) begin 
        req.f_sample= clk_if.freq_hz; 
      end else begin 
        req.f_sample= 32'd50_000_000; 
      end
      
      // -------------------
      
      start_item(req); 
      // Ciclos de reset
      // Bloques si está desactivada la aleatorización
     
	 // inputs
	 
    if(!cfg.use_random.len_PRI) begin
        req.len_PRI.rand_mode(0);
        activate_lenPRI_constraint(-1); 
        if(vita_counter>n_wave[0])
             req.len_PRI=cfg.fixed.len_PRI;
        else 
            req.len_PRI=0; 
    end

      // hay que desactivar también los constraints asociados
    if(!cfg.use_random.duration_wave) begin 
        req.duration_wave.rand_mode(0); 
        if(vita_counter>n_wave[0])
            req.duration_wave=cfg.fixed.duration_wave;
        else 
            req.duration_wave=0;  
    end
      
	if(!cfg.use_random.type_wave) begin
        req.type_wave.rand_mode(0); 
        
        req.type_wave=cfg.fixed.type_wave;
       
	end

    if(!cfg.use_random.bandwidth) begin
        req.bandwidth.rand_mode(0); 
        activate_bandwidth_constraint(-1);
        if(vita_counter>n_wave[0])
            req.bandwidth=cfg.fixed.bandwidth;
        else 
            req.bandwidth=0;  
    end
	  
    if(!cfg.use_random.f_signal) begin
        req.f_signal.rand_mode(0); 
        activate_f_signal_constraint(-1);
        if(vita_counter>n_wave[0])
             req.f_signal=cfg.fixed.f_signal;
        else 
            req.f_signal=0; 
    end
   
	if(!cfg.use_random.t_ramp) begin
        req.t_ramp.rand_mode(0); 
        activate_t_ramp_constraint(-1);
        if(vita_counter>n_wave[0])
            req.t_ramp=cfg.fixed.t_ramp;
        else 
            req.t_ramp=0;       
	end
	
    if(!cfg.use_random.gain_percent) begin
        req.gain_percent.rand_mode(0); 
        activate_gain_percent_constraint(-1);
        if(vita_counter>n_wave[0])
            req.gain_percent=cfg.fixed.gain_percent;
        else 
            req.gain_percent=0;       
	end
	
	// Delays
	if(!cfg.use_random.vita_delay) begin    
        if(vita_counter>n_wave[0])
            vita_delay=cfg.fixed.vita_delay;
        else 
            vita_delay=40;       
	end	
	
	if(!cfg.use_random.reset_delay) begin
        if(vita_counter>n_wave[0])
            reset_delay=cfg.fixed.reset_delay;
        else 
            reset_delay=40;       
	end
	
    if(!cfg.use_random.sRun_delay) begin
        if(vita_counter>n_wave[0])
            sRun_delay=cfg.fixed.sRun_delay;
        else 
            sRun_delay=n_wave[0];       
	end
	
		if(!cfg.use_random.sRun_drop) begin
        if(vita_counter>n_wave[0])
            sRun_drop=cfg.fixed.sRun_drop;
        else 
            sRun_drop=40;       
	end
	///////////// Fin de comportamiento fijado
	
	///////////// Manejo de test_mode 2 
	if(cfg.test_mode==2) begin
		
		if(vita_counter<n_wave[1]) begin // hasta 1/16 // busqueda agresiva del fallo 
			cfg.sel.len_PRI = 0;
			cfg.sel.bandwidth = 0;
			cfg.sel.f_signal = 0;
			cfg.sel.t_ramp = 0;
			cfg.sel.gain_percent = 0;
			cfg.sel.vita_delay = 1;  // a 0 para forzar errores de desfase
			cfg.sel.sRun_drop = 1;   // igual
			cfg.sel.reset_delay = 0;
			cfg.sel.sRun_delay = 0;
			
		end else if(vita_counter<n_wave[2]) begin // hasta 1/4 // No debería fallar 
			cfg.sel.len_PRI = 0;
			cfg.sel.bandwidth = 0;
			cfg.sel.f_signal = 0;
			cfg.sel.t_ramp = 0;
			cfg.sel.gain_percent = 0;
			cfg.sel.vita_delay = 1;
			cfg.sel.reset_delay = 1;
			cfg.sel.sRun_delay = 1;
			cfg.sel.sRun_drop = 1;
		end else if(vita_counter<n_wave[3]) begin // 1/2
			cfg.sel.len_PRI = 1;
			cfg.sel.bandwidth = 1;
			cfg.sel.f_signal = 1;
			cfg.sel.t_ramp = 1;
			cfg.sel.gain_percent = 1;
			cfg.sel.vita_delay = 2;
			cfg.sel.reset_delay = 2;
			cfg.sel.sRun_delay = 2;
			cfg.sel.sRun_drop = 2;
		end else begin // Segunda mitad
			cfg.sel.len_PRI = 2;
			cfg.sel.bandwidth = 2;
			cfg.sel.f_signal = 2;
			cfg.sel.t_ramp = 2;
			cfg.sel.gain_percent = 1;
			cfg.sel.vita_delay = 3;
			cfg.sel.reset_delay = 3;
			cfg.sel.sRun_delay = 3;
			cfg.sel.sRun_drop = 3;
		end
	// secuencia usando n_wave
	end  

      
    if(clk) begin  // Solo a flanco positivo de reloj actualiza todo el resto de señales aparte del reloj     

        if(vita_counter<n_wave[0]) begin // solo hace reset al inicio, este test no compueba ninguna interacción del reset
            req.reset=1;	// FALTA INTEGRACIÓN DE PERIODICIDAD DE SEÑAL DE RESET
        
        end else if((vita_counter - prev_reset_counter) >= reset_delay  ) begin
            req.reset = 1;
            prev_reset_counter = vita_counter;
            if(cfg.use_random.reset_delay) begin
            
                if(cfg.sel.reset_delay>3) begin 
                    randomize(aux_sel) with {aux_sel inside {[0:3]};};
                end else begin 
                    aux_sel= cfg.sel.reset_delay;
                end
                case(aux_sel)
                    0: randomize(reset_delay) with {reset_delay inside {[32768:65536]};};
                    1: randomize(reset_delay) with {reset_delay inside {[65536:262144]};};
                    2: randomize(reset_delay) with {reset_delay inside {[262144:1048576]};};
                    3: randomize(reset_delay) with {reset_delay inside {[1048576:4194304]};};
                endcase
                
                //reset_delay=5;
            end
                 
        end else begin 
            req.reset=0;
        end
        prev_reset= req.reset;
         
          
        
        //////////////Bloque de manejo de señal sRun
        //$display("vita=%d - prev_sRun=%d  >= freq_sRun=%d",vita_counter,prev_sRun_counter,freq_sRun);
        if(vita_counter<n_wave[0]) begin
            req.sRun= 0;
        end else if( (vita_counter - prev_sRun_counter) >= sRun_delay || ( req.reset && vita_counter>n_wave[0] ) ) begin
            req.sRun= 0;
            prev_sRun_counter= vita_counter; 
			if(cfg.use_random.sRun_delay) begin
				if(cfg.sel.sRun_delay>3) begin 
				    randomize(aux_sel) with {aux_sel inside {[0:3]};}; // 
				end else begin 
				    aux_sel= cfg.sel.sRun_delay;
				end
				case(aux_sel)
					0: randomize(sRun_delay) with {sRun_delay inside {[1024:2047]};};
					1: randomize(sRun_delay) with {sRun_delay inside {[2048:8191]};};
					2: randomize(sRun_delay) with {sRun_delay inside {[8192:32767]};};
					3: randomize(sRun_delay) with {sRun_delay inside {[32768:262114]};};
				endcase
			end
			if(cfg.use_random.sRun_drop) begin
			
				if(cfg.sel.sRun_drop>3) begin 
				    randomize(aux_sel) with {aux_sel inside {[1:3]};};
				end else begin 
				    aux_sel= cfg.sel.sRun_drop;
				end
				case(aux_sel)
					0: randomize(sRun_drop) with { sRun_drop inside{[4:12]};}; // [1:8] Busca error!
					1: randomize(sRun_drop) with { sRun_drop inside{[8:40]};};
					2: randomize(sRun_drop) with { sRun_drop inside{[40:60]};};
					3: randomize(sRun_drop) with { sRun_drop inside{[60:80]};};
				endcase
			end
        sRun_delay_cont=0;           
        end else if(sRun_delay_cont<sRun_drop-1) begin // introduce delay al conducir de nuevo el reset
            req.sRun=0; // if contador < val aleat
            // contador para el delay 
            sRun_delay_cont=sRun_delay_cont+1;
        end else begin
            req.sRun = 1;
        end
        prev_sRun= req.sRun; // necesario para el negedge de sClk
       /////////////////////////////
          
        // reacciona al valor de sRun, por lo que debe ir después de este
        if(!req.sRun && !req.reset &&  !sRun_delay_cont || ( req.reset && vita_counter>n_wave[0] )) begin // si cae sRun
			if(cfg.use_random.vita_delay) begin
			
				if(cfg.sel.vita_delay>3) begin randomize(aux_sel) with {aux_sel inside {[1:3]};};
				end else begin aux_sel= cfg.sel.vita_delay;
				end
				
				case(aux_sel)
					0: randomize(vita_delay) with { vita_delay inside {[30:38]};}; //[1:34] Busca error!
					1: randomize(vita_delay) with { vita_delay inside {[34:63]};}; 
					2: randomize(vita_delay) with { vita_delay inside {[64:127]};};
					3: randomize(vita_delay) with { vita_delay inside {[128:255]};};
				endcase
                   
			
			//$display("Postajuste vita_delay=%d",vita_delay);
			//vita_delay=15;
			end
			
			`uvm_info("IN_SEQ", $sformatf("sRun_drop=%d vita_delay=%d vita_counter=%d",sRun_drop,vita_delay,vita_counter), UVM_HIGH)
 
			vita_delay=sRun_drop+vita_delay; // ASEGURA QUE VITA_TIME_TRIGGER SUCEDA DESPUÉS DE ACCIONAR SRUN -- fuera del if use_random.vita_delay lo suma también al sRun_drop aleatorizado 
           
            lastTrigger=vita_counter+vita_delay;
            // $display("lastTrigger=%d vitacounter=%d t_delay=%d",lastTrigger,vita_counter,trigger_delay);
            req.vita_time_trigger=lastTrigger;
           

            // Selecciona constraints 
            // si sel es negativo, desactiva constraints relacionados, si es mayor a las opciones posibles se aleatoriza la selección
            if(cfg.use_random.f_signal)
                activate_f_signal_constraint(cfg.sel.f_signal);
            if(cfg.use_random.bandwidth)          
                activate_bandwidth_constraint(cfg.sel.bandwidth);
            if(cfg.use_random.t_ramp)
                activate_t_ramp_constraint(cfg.sel.t_ramp);
            if(cfg.use_random.gain_percent)
                activate_gain_percent_constraint(cfg.sel.gain_percent);    
            if(cfg.use_random.len_PRI) 
                activate_lenPRI_constraint(cfg.sel.len_PRI);
            
            assert(req.randomize());
               
            prev_f_signal = req.f_signal;
            prev_bandwidth = req.bandwidth;
            prev_t_ramp = req.t_ramp;
            prev_duration_wave = req.duration_wave;
            prev_lenPRI = req.len_PRI;
            prev_type_wave = req.type_wave;
            prev_gain_percent = req.gain_percent;
            
            `uvm_info("IN_SEQ", $sformatf("type_wave=%d",prev_type_wave), UVM_HIGH)
        end else begin // sRun se mantiene de un ciclo al siguiente
            req.vita_time_trigger=lastTrigger;
            
            req.f_signal = prev_f_signal; 
            req.bandwidth = prev_bandwidth; 
            req.t_ramp = prev_t_ramp;
            req.gain_percent =prev_gain_percent;
            
            req.duration_wave = prev_duration_wave;
            req.len_PRI = prev_lenPRI;
            
            req.type_wave = prev_type_wave;
        end   
          
    end else begin // EN FLANCO NEGATIVO DE sClk 
        req.vita_time_trigger=lastTrigger;
        req.f_signal = prev_f_signal; 
        req.bandwidth = prev_bandwidth; 
        req.t_ramp = prev_t_ramp;
        req.gain_percent =prev_gain_percent;
        req.type_wave = prev_type_wave;
        req.sRun = prev_sRun;
        req.reset = prev_reset;
        req.duration_wave = prev_duration_wave;
        req.len_PRI = prev_lenPRI;
        
    end
     

    //  $display("i=%d reset=%d typewave=%d",i,req.reset,req.type_wave);
    finish_item(req); // send to driver
    get_response(rsp); // rsp se crea en driver!
end // fin del for exterior
  cfg.test_done=1;
  
endtask 


endclass