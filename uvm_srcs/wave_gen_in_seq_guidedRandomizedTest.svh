class wave_gen_in_seq_guidedRandomizedTest extends wave_gen_in_basic_seq;
  `uvm_object_utils(wave_gen_in_seq_guidedRandomizedTest)
      // OBSOLETO desde creación de CustomRandTest
  function new(string name = "wave_gen_in_seq_guidedRandomizedTest");
    super.new(name);
  endfunction
logic [31:0] freq_test = 200e6; // Frec de muestreo
logic [63:0] n_wave[0:2]   = {50, 2.5e5, 4.5e5}; // Posible utilizarlo para cambiar constraints en runtime
logic [15:0] freq_sRun = n_wave[0]; // Valor por defecto antes de aleatorizar.
                                // TENGO QUE ALEATORIZAR ESTO TAMBIÉN 

logic [63:0] lastTrigger = 0;
logic [63:0] prev_sRun_counter = n_wave[0]; // el primer run sincronizado con drop reset

// Almacena todos los datos restantes para volverlos a conducir en flanco negativo del reloj
logic [31:0] prev_f_signal;
logic [31:0] prev_bandwidth;
logic [31:0] prev_f_ramp;
logic [31:0] prev_lenPRI;
logic [31:0] prev_duration_wave;


logic [2:0] prev_type_wave;
logic prev_reset;
logic prev_sRun;
logic [7:0] sRun_delay_cont;

rand logic [7:0] sRun_delay;
randc logic [7:0] trigger_delay;

virtual task body();
  

   for(int i=0;i<`NO_OF_TRANSACTIONS;i++) begin ///////// NUMERO DE TRANSACCIONES POR TEST // NO_OF_TRANSACTIONS se plantea cono timeout
      // NO SE PLANTEA QUE NI EL VITA_TIMER NI EL RELOJ HAGAN COSAS RARAS -- quizá se podría mover al base. 
   //   $display("config inseq: Data Output: reset=0x%h, vita_trigger=0x%h", cfg.use_random__reset, cfg.use_random__vita_time_trigger);
      req = wave_gen_in_transaction::type_id::create("req");
     // activate_sync_freq_constraints(-1); // Desactiva todos los constraints de frec de señales
      
      
      clk=~clk;
      req.sClk=clk;
      // No randomizados
      
      if(clk) 
        vita_counter=vita_counter+1; // solo actualiza a flanco positivo de reloj        
      req.vita_time=vita_counter;  // crea un req por item de la secuencia, por lo que se necesita guardar el valor previo aparte
      
      req.f_sample=freq_test;
      
      
      
      // -------------------
      
      start_item(req); 
      // Ciclos de reset
      // Bloques si está desactivada la aleatorización
     
    if(!cfg.use_random__len_PRI) begin
        req.len_PRI.rand_mode(0);
        activate_lenPRI_constraint(-1); 
        if(vita_counter>n_wave[0])
             req.len_PRI=16384;
        else 
            req.len_PRI=0; 
      end

      // hay que desactivar también los constraints asociados
      if(!cfg.use_random__duration_wave) begin
        req.duration_wave.rand_mode(0); 
        if(vita_counter>n_wave[0])
            req.duration_wave=8192;
        else 
            req.duration_wave=0;  
      end
      
      if(!cfg.use_random__f_signal) begin
        req.f_signal.rand_mode(0); 
        activate_f_signal_constraint(-1);
        if(vita_counter>n_wave[0])
             req.f_signal=80000;
        else 
            req.f_signal=0; 
      end

      
      if(!cfg.use_random__bandwidth) begin
        req.bandwidth.rand_mode(0); 
        activate_bandwidth_constraint(-1);
        if(vita_counter>n_wave[0])
            req.bandwidth=2e6;
        else 
            req.bandwidth=0;  
      end
      
      if(!cfg.use_random__f_ramp) begin
        req.f_ramp.rand_mode(0); 
        activate_f_ramp_constraint(-1);
        if(vita_counter>n_wave[0])
            req.f_ramp=4096;
        else 
            req.f_ramp=0;       
      end

      
    if(clk) begin  // Solo a flanco positivo de reloj actualiza todo el resto de señales aparte del reloj     
        
        
        if(vita_counter<n_wave[0]) begin // solo hace reset al inicio, este test no compueba ninguna interacción del reset
            req.reset=1;
        end else begin 
            req.reset=0;
        end
        prev_reset= req.reset;
          
          
        
        //////////////Bloque de manejo de señal sRun
        //$display("vita=%d - prev_sRun=%d  >= freq_sRun=%d",vita_counter,prev_sRun_counter,freq_sRun);
        if(vita_counter<=n_wave[0]) begin
            req.sRun= 0;
        end else if( (vita_counter - prev_sRun_counter) >= freq_sRun ) begin
            req.sRun= 0;
            prev_sRun_counter= vita_counter;    
            case(cfg.sRun_freq_sel)
                0: randomize(freq_sRun) with {freq_sRun inside {[256:511]};};
                1: randomize(freq_sRun) with {freq_sRun inside {[512:2047]};};
                2: randomize(freq_sRun) with {freq_sRun inside {[2048:16383]};};
                3: randomize(freq_sRun) with {freq_sRun inside {[16384:65535]};};
            endcase
                
            case(cfg.sRun_delay_sel)
                0: sRun_delay = 0;
                1: randomize(sRun_delay) with { sRun_delay inside{[1:10]};};
                2: randomize(sRun_delay) with { sRun_delay inside{[10:40]};};
                3: randomize(sRun_delay) with { sRun_delay inside{[40:80]};};
            endcase
            sRun_delay_cont=0;        
        end else if(sRun_delay_cont<sRun_delay) begin // introduce delay al conducir de nuevo el reset
            req.sRun=0; // if contador < val aleat
            // contador para el delay 
            sRun_delay_cont=sRun_delay_cont+1;
        end else begin
            req.sRun = 1;
        end
        prev_sRun= req.sRun; // necesario para el negedge de sClk
       /////////////////////////////
          
        // reacciona al valor de sRun, por lo que debe ir después de este
        if(!req.sRun && !req.reset &&  !sRun_delay_cont) begin // si cae sRun
            case(cfg.vtrigger_delay_sel)
                0: randomize(trigger_delay) with { trigger_delay inside {[0:7]};};
                1: randomize(trigger_delay) with { trigger_delay inside {[8:63]};};
                2: randomize(trigger_delay) with { trigger_delay inside {[64:127]};};
                3: randomize(trigger_delay) with { trigger_delay inside {[128:255]};};
            endcase
                     
            lastTrigger=vita_counter+trigger_delay;
            // $display("lastTrigger=%d vitacounter=%d t_delay=%d",lastTrigger,vita_counter,trigger_delay);
            req.vita_time_trigger=lastTrigger;
           

            // Selecciona constraints 
            // un num no valido resulta en la desactivación de todos los constraits, pensado para comportamiento fijo
            if(cfg.use_random__f_signal)
                activate_f_signal_constraint(cfg.f_signal_sel);
            if(cfg.use_random__bandwidth)          
                activate_bandwidth_constraint(cfg.bandwidth_sel);
            if(cfg.use_random__f_ramp)
                activate_f_ramp_constraint(cfg.f_ramp_sel);
           
            if(cfg.use_random__len_PRI) 
                activate_lenPRI_constraint(cfg.lenPri_sel);
            
            assert(req.randomize());
               
            prev_f_signal = req.f_signal;
            prev_bandwidth = req.bandwidth;
            prev_f_ramp = req.f_ramp;
            prev_duration_wave = req.duration_wave;
            prev_lenPRI = req.len_PRI;
            
            prev_type_wave = req.type_wave; 
        end else begin // sRun se mantiene de un ciclo al siguiente
            req.vita_time_trigger=lastTrigger;
            
            req.f_signal = prev_f_signal; 
            req.bandwidth = prev_bandwidth; 
            req.f_ramp = prev_f_ramp;
            req.duration_wave = prev_duration_wave;
            req.len_PRI = prev_lenPRI;
            
            req.type_wave = prev_type_wave;
        end   
          
    end else begin // EN FLANCO NEGATIVO DE sClk 
        req.vita_time_trigger=lastTrigger;
        req.f_signal = prev_f_signal; 
        req.bandwidth = prev_bandwidth; 
        req.f_ramp = prev_f_ramp;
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
  
endtask 

endclass