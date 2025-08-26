class wave_gen_in_seq_lenTest extends wave_gen_in_basic_seq;
  `uvm_object_utils(wave_gen_in_seq_lenTest)
      // OBSOLETO desde creación de CustomRandTest
  function new(string name = "wave_gen_in_seq_lenTest");
    super.new(name);
  endfunction
logic [31:0] freq_test = 200e6; // Frec de muestreo
logic [63:0] n_wave[0:2]   = {50, 2.5e5, 4.5e5}; // Posible utilizarlo para cambiar constraints en runtime
logic [15:0] freq_sRun = 12288; // Numero de muestras entre cada reactivación de sRun

logic [63:0] lastTrigger = 0;
logic [63:0] prev_sRun_counter = n_wave[0]; // el primer run sincronizado con drop reset

// Almacena todos los datos restantes para volverlos a conducir en flanco negativo del reloj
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
      activate_sync_freq_constraints(-1); // Desactiva todos los constraints de frec de señales
      
      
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
      // Estaticos en el test
    if(!cfg.use_random__f_signal) begin
            req.f_signal.rand_mode(0); 
            if(vita_counter>n_wave[0])
                 req.f_signal=80000;
            else 
                req.f_signal=0; 
      end

      
      if(!cfg.use_random__bandwidth) begin
            req.bandwidth.rand_mode(0); 
            if(vita_counter>n_wave[0])
                req.bandwidth=2e6;
            else 
                req.bandwidth=0;  
      end
      
      if(!cfg.use_random__f_ramp) begin
            req.f_ramp.rand_mode(0); 
            if(vita_counter>n_wave[0])
                req.f_ramp=4096;
            else 
                req.f_ramp=0;       
      end
      
      if(clk) begin  // deben estar sincronizados con el reloj
          
          
     //     if(!cfg.use_random__reset) begin
     //           req.reset.rand_mode(0);
                if(vita_counter<n_wave[0]) begin
                    req.reset=1;
                end else begin 
                    req.reset=0;
                end
                prev_reset= req.reset;
     //     end

          
          
      //      if(!cfg.use_random__sRun) begin
      //          req.sRun.rand_mode(0); 
                //$display("vita=%d - prev_sRun=%d  >= freq_sRun=%d",vita_counter,prev_sRun_counter,freq_sRun);
                if(vita_counter<=n_wave[0]) begin // solo maneja el reset
                    req.sRun= 0;
                end else if( (vita_counter - prev_sRun_counter) >= freq_sRun ) begin // cada cuanto se lleva a 0
                    req.sRun= 0;
                    prev_sRun_counter= vita_counter;    
                    // semi aleat delay de sRun
                    randomize(sRun_delay) with { sRun_delay inside{[10:80]};};
                    // set contador a 0 -- Inicializarlo a 0 me permite actualizar los valores en Run0 en lugar de en Run1
                    sRun_delay_cont=0;
                end else if(sRun_delay_cont<sRun_delay) begin // introduce delay al conducir de nuevo el reset
                    req.sRun=0; // if contador < val aleat
                    // contador para el delay 
                    sRun_delay_cont=sRun_delay_cont+1;
                end else begin
                    req.sRun = 1;
                end
                prev_sRun= req.sRun;
      //    end
          
    
    
          
          // reacciona al valor de sRun, por lo que debe ir después de este
          if(!req.sRun && !req.reset && !sRun_delay_cont) begin
            
            randomize(trigger_delay) with { trigger_delay inside {[40:255]}; };

            
            lastTrigger=vita_counter+trigger_delay;
         //   $display("lastTrigger=%d vitacounter=%d t_delay=%d",lastTrigger,vita_counter,trigger_delay);
            req.vita_time_trigger=lastTrigger;
            // selector de constraints para lenPRI --- Necesario desactivar constraints conflictivas 
            activate_lenPRI_constraint(1);
            assert(req.randomize());
            
            
            prev_lenPRI = req.len_PRI;
            prev_duration_wave = req.duration_wave;
            prev_type_wave = req.type_wave;
           
            
          end else begin 
            req.vita_time_trigger=lastTrigger;
            req.len_PRI = prev_lenPRI;
            req.duration_wave = prev_duration_wave;
            req.type_wave = prev_type_wave;
          end   
      
      end else begin
        req.vita_time_trigger=lastTrigger;
        req.len_PRI = prev_lenPRI;
        req.duration_wave = prev_duration_wave;
        req.type_wave = prev_type_wave;
        req.sRun = prev_sRun;
        req.reset = prev_reset;
        
      
      end
     

      //  $display("i=%d reset=%d typewave=%d",i,req.reset,req.type_wave);
      finish_item(req); // send to driver
      get_response(rsp); // rsp se crea en driver!
    end
  
  endtask

endclass