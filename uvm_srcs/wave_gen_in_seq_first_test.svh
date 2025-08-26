class wave_gen_in_seq_first_test extends wave_gen_in_basic_seq;
  `uvm_object_utils(wave_gen_in_seq_first_test)
    // correspondiente a test4testing -- nada aleatorizado.
    // OBSOLETO desde creación de CustomRandTest
  function new(string name = "wave_gen_in_seq_first_test");
    super.new(name);
  endfunction
//logic [63:0] n_wave[0:2] = {64'd500,64'd2.5e5,64'd4.5e5}; //  

logic [63:0] n_wave[0:2]   = {500, 2.5e5, 4.5e5};
logic [63:0] lastTrigger = 0 ;
logic [31:0] freq_test = 200e6;
  virtual task body();
  

   for(int i=0;i<`NO_OF_TRANSACTIONS;i++) begin ///////// NUMERO DE TRANSACCIONES POR TEST
      // NO SE PLANTEA QUE NI EL VITA_TIMER NI EL RELOJ HAGAN COSAS RARAS -- quizá se podría mover al base. 
   //   $display("config inseq: Data Output: reset=0x%h, vita_trigger=0x%h", cfg.use_random__reset, cfg.use_random__vita_time_trigger);
      req = wave_gen_in_transaction::type_id::create("req");
      
      
      
      clk=~clk;
      req.sClk=clk;
      // Non randomized data
      if(clk) 
        vita_counter=vita_counter+1; // solo actualiza a flanco positivo de reloj        
      req.vita_time=vita_counter;  // crea un req por item de la secuencia, por lo que se necesita guardar el valor previo aparte
      req.f_sample=freq_test;
      
      
      
      // -------------------
      
      start_item(req); 
      // Randomize
     // if(!cfg.use_random__reset) begin
     //       req.reset.rand_mode(0);
            if(i<n_wave[0]) begin
                req.reset<=1;
            end else begin 
                req.reset<=0;
            end
     // end

      if(!cfg.use_random__len_PRI) begin
        req.len_PRI.rand_mode(0);
            if(i>n_wave[0])
                req.len_PRI=32'd32000;
            else 
                req.len_PRI=32'd0;  
      end
      if(!cfg.use_random__duration_wave) begin
            req.duration_wave.rand_mode(0);
            if(i>n_wave[0])
                req.duration_wave=32'd18000;
            else 
                req.duration_wave=32'd0;       
      end
      if(!cfg.use_random__type_wave) begin
            req.type_wave.rand_mode(0);         
            if(i<n_wave[0]) begin
                req.type_wave= 0;
            end else if(i>=n_wave[0] && i<n_wave[1]) begin
                req.type_wave= 0;
            end else if(i>=n_wave[1] && i<n_wave[2]) begin
                req.type_wave= 1;
            end else begin
                req.type_wave= 2;
            end
      end
   //   if(!cfg.use_random__sRun) begin
   //         req.sRun.rand_mode(0); 
            if(i<=n_wave[0]) begin
                req.sRun= 0;
            end else if((i == n_wave[1]) || (i ==n_wave[2])) begin
                req.sRun= 0;    
            end else begin
                req.sRun = 1;
            end
    //  end
      if(!cfg.use_random__f_signal) begin
            req.f_signal.rand_mode(0); 
            if(i>n_wave[0])
                 req.f_signal=80000;
            else 
                req.f_signal=0; 
      end

      
      if(!cfg.use_random__bandwidth) begin
            req.bandwidth.rand_mode(0); 
            if(i>n_wave[0])
                req.bandwidth=2e6;
            else 
                req.bandwidth=0;  
      end
      
      if(!cfg.use_random__f_ramp) begin
            req.f_ramp.rand_mode(0); 
            if(i>n_wave[0])
                req.f_ramp=8000;
            else 
                req.f_ramp=0; 
            
      end
      
      // reacciona al valor de sRun, por lo que debe ir después de este
      if(req.sRun==0) begin
        lastTrigger=vita_counter+40;
        req.vita_time_trigger=lastTrigger;
      end else begin 
        req.vita_time_trigger=lastTrigger;
      end   
      
      
      assert(req.randomize());  // lo que no se haya aleatorizado, se actualizaría aquí
        // de cara a proximos tests se utilizará req.randomize() with {} marcando explicitamente las variables a aleatoriza
      //  $display("i=%d reset=%d typewave=%d",i,req.reset,req.type_wave);
      finish_item(req); // send to driver
      get_response(rsp); // rsp se crea en driver!
    end
  
  endtask

endclass