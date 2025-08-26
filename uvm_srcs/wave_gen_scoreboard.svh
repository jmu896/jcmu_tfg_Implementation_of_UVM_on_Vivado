`ifndef WAVE_GEN_SCOREBOARD 
`define WAVE_GEN_SCOREBOARD
class wave_gen_scoreboard extends uvm_scoreboard;
 `uvm_component_utils(wave_gen_scoreboard)

// Interface de Modelo de referencia  
wave_gen_ref_model_transaction actual, expected;
// Puerto de analisis del driver input
uvm_analysis_export#(wave_gen_in_transaction) input_port;
wave_gen_in_transaction in_trans;
uvm_tlm_analysis_fifo#(wave_gen_in_transaction) input_port_fifo;
// Puerto de analisis del monitor output
uvm_analysis_export#(wave_gen_out_transaction) output_port;
wave_gen_out_transaction out_trans;
uvm_tlm_analysis_fifo#(wave_gen_out_transaction) output_port_fifo;


virtual wave_gen_ref_model_interface vif;

uvm_analysis_port #(wave_gen_ref_model_transaction) sb2cov_port;

bit ignoreNext=0; // flag detecta desfase

logic [63:0] desyncFail=0;
logic signed [15:0] err_I; 
logic signed [15:0] err_Q;
parameter real two_pi = 2* $acos(-1);
logic signed [63:0] com_error_I =0; 
logic signed [63:0] com_error_Q =0;
logic [63:0] valid_samp =0; 

typedef enum logic [1:0] { 
    IDLE,
    INIT_T,
    ACOM,
    ZEROS
    } state_t;
state_t state = IDLE;
integer pulse_cont=0;

  real rmse_I; // no pueden estar declaradas solo en la extract_phase
  real rmse_Q;
  real Imin_phase;
  real Imax_phase;
  real Qmin_phase;
  real Qmax_phase;

logic signed [31:0] max_error_I = 0;
logic signed [31:0] min_error_I = 0;
logic signed [31:0] max_error_Q = 0;
logic signed [31:0] min_error_Q = 0;
bit first_error = 1; // para inicializar min en la primera muestra válida

logic [63:0] vita_max_errors [0:3]; 



  // Histogramas para errores
localparam int NUM_BINS = `NUM_BINS;       // Impares para que sea simetrico
localparam int MID      = NUM_BINS/2;
localparam int BIN_SIZE = `BIN_SIZE;        // cuantos valores cubre cada bin 

int error_histogram_I[NUM_BINS];
int error_histogram_Q[NUM_BINS];
int underflow_I = 0, overflow_I  = 0; 
int underflow_Q = 0, overflow_Q  = 0; 
int under1pc_I = 0,under2pc_I = 0, under3pc_I = 0, over1pc_I  = 0, over2pc_I  = 0, over3pc_I  = 0;
int under1pc_Q = 0,under2pc_Q = 0, under3pc_Q = 0, over1pc_Q  = 0, over2pc_Q  = 0, over3pc_Q  = 0; 

int csv_file; // csv del conteo de errores al final de un test
int csv_chirps; // vuelca todas las muestras válidas a un csv -- Usado para el analisis del chirp
// constructor
  ///////////////////////////////////////////////////////////////////////////////
  // Method name : new
  // Description : Constructor 
  ///////////////////////////////////////////////////////////////////////////////
  function new (string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new
// fase build
  ///////////////////////////////////////////////////////////////////////////////
  // Method name : build-phase 
  // Description : construct the components such as.. driver,monitor,sequencer..etc
  ///////////////////////////////////////////////////////////////////////////////
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    input_port = new("input_port", this);
    output_port = new("output_port", this);
    input_port_fifo = new("input_port_fifo", this);
    output_port_fifo = new("output_port_fifo", this);
      
  actual = wave_gen_ref_model_transaction::type_id::create("actual", this);
  expected = wave_gen_ref_model_transaction::type_id::create("expected", this);
    if(!uvm_config_db#(virtual wave_gen_ref_model_interface)::get(this, "", "intf_ref", vif))
       `uvm_fatal("NO_VIF",{"virtual interface must be set for: ",get_full_name(),".vif"});
  sb2cov_port = new("sb2cov_port", this);
  //csv_chirps = $fopen("chirps.csv", "w");
  
  endfunction : build_phase
// fase conexión
    // necesario con FIFO
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    output_port.connect(output_port_fifo.analysis_export);
    input_port.connect(input_port_fifo.analysis_export);
  endfunction : connect_phase
// fase run
//      Lee driver input
//      Vuelca a modelo de ref
//      Lee monitor output
//      Lee outputs de modelo de ref atraves de su interface
//      Hace comparación y llamadas a métricas de error 

  task run_phase(uvm_phase phase);
        forever begin   // hay lógica extra para resincronizar en caso de que haya desfase 
                        // Esta corrección está para detectar un desfase sin desechar la onda entera                      
            input_port_fifo.get(in_trans);
            output_port_fifo.get(out_trans);
            build_actual();
            build_actual_out();
            if(!ignoreNext) begin
                send_to_ref_model();
                @(vif.rc_sb);
                get_from_ref_model();
                if(actual.sClk) begin
                    compare_data();
                    if(!ignoreNext) begin
                        rmse_sum();
                        sb2cov_port.write(actual);
                    end
                end 
            end else begin
                ignoreNext=0;
            end 
        end
  endtask
  
  task send_to_ref_model();
    vif.dr_sb.reset <= in_trans.reset;
    vif.dr_sb.sClk <= in_trans.sClk;
    vif.dr_sb.vita_time <= in_trans.vita_time;
    vif.dr_sb.vita_time_trigger <= in_trans.vita_time_trigger;
    vif.dr_sb.len_PRI <= in_trans.len_PRI;
    vif.dr_sb.duration_wave <= in_trans.duration_wave;
    vif.dr_sb.type_wave <= in_trans.type_wave;
    vif.dr_sb.sRun <= in_trans.sRun;
    vif.dr_sb.f_signal <= in_trans.f_signal;
    vif.dr_sb.f_sample <= in_trans.f_sample;
    vif.dr_sb.bandwidth <= in_trans.bandwidth;
    vif.dr_sb.t_ramp <= in_trans.t_ramp;
    vif.dr_sb.gain_percent <= in_trans.gain_percent;
    
  endtask
  task get_from_ref_model();

   expected.reset = vif.rc_sb.reset;
   expected.sClk = vif.rc_sb.sClk;

   expected.vita_time = vif.rc_sb.vita_time;
   expected.vita_time_trigger = vif.rc_sb.vita_time_trigger;
   expected.len_PRI = vif.rc_sb.len_PRI;
   expected.duration_wave = vif.rc_sb.duration_wave;
   expected.type_wave = vif.rc_sb.type_wave;
   expected.sRun = vif.rc_sb.sRun;
   expected.f_signal = vif.rc_sb.f_signal;
   expected.f_sample = vif.rc_sb.f_sample;
   expected.bandwidth = vif.rc_sb.bandwidth;
   expected.t_ramp = vif.rc_sb.t_ramp;
   expected.o_tdataI = vif.rc_sb.o_tdataI;
   expected.o_tdataQ = vif.rc_sb.o_tdataQ;
   expected.o_tvalid = vif.rc_sb.o_tvalid;
   expected.system_ready = vif.rc_sb.system_ready;
   expected.gain_percent = vif.rc_sb.gain_percent;
   
   expected.o_phase = vif.rc_sb.o_phase;
   
  endtask
    task build_actual();
    actual.reset = in_trans.reset;
    actual.sClk = in_trans.sClk;
    actual.vita_time = in_trans.vita_time;
    actual.vita_time_trigger = in_trans.vita_time_trigger;
    actual.len_PRI = in_trans.len_PRI;
    actual.duration_wave = in_trans.duration_wave;
    actual.type_wave = in_trans.type_wave;
    actual.sRun = in_trans.sRun;
    actual.f_signal = in_trans.f_signal;
    actual.f_sample = in_trans.f_sample;
    actual.bandwidth = in_trans.bandwidth;
    actual.t_ramp = in_trans.t_ramp;
    actual.gain_percent = in_trans.gain_percent;
    endtask
    
    task build_actual_out();
    actual.o_tdataI = out_trans.o_tdataI;
    actual.o_tdataQ = out_trans.o_tdataQ;
    actual.o_tvalid = out_trans.o_tvalid;
    actual.system_ready = out_trans.system_ready;
    
    endtask
  task compare_data();
    
    if(actual.reset != expected.reset) `uvm_warning("SCOREBOARD", "RESET FAILED")
    if(actual.sClk != expected.sClk) `uvm_warning("SCOREBOARD", "sClk FAILED")
    if(actual.vita_time != expected.vita_time) `uvm_warning("SCOREBOARD", "vita_time FAILED")
    if(actual.vita_time_trigger != expected.vita_time_trigger) `uvm_warning("SCOREBOARD", "vita_time_trigger FAILED")
    if(actual.len_PRI != expected.len_PRI) `uvm_warning("SCOREBOARD", "len_PRI FAILED")
    if(actual.duration_wave != expected.duration_wave) `uvm_warning("SCOREBOARD", "duration_wave FAILED")
    if(actual.type_wave != expected.type_wave) `uvm_warning("SCOREBOARD", "type_wave FAILED")
    if(actual.sRun != expected.sRun) `uvm_warning("SCOREBOARD", "sRun FAILED")
    if(actual.f_signal != expected.f_signal) `uvm_warning("SCOREBOARD", "f_signal FAILED")
    if(actual.f_sample != expected.f_sample) `uvm_warning("SCOREBOARD", "f_sample FAILED")
    if(actual.bandwidth != expected.bandwidth) `uvm_warning("SCOREBOARD", "bandwidth FAILED")
    if(actual.t_ramp != expected.t_ramp) `uvm_warning("SCOREBOARD", "t_ramp FAILED")
    // lo raro sería que diera exactamente igual. 
   // if(actual.o_tdataI != expected.o_tdataI) `uvm_warning("SCOREBOARD", "o_tdataI FAILED") 
   // if(actual.o_tdataQ != expected.o_tdataQ) `uvm_warning("SCOREBOARD", "o_tdataI FAILED")
    if((actual.o_tvalid != expected.o_tvalid)) begin
        `uvm_warning("SCOREBOARD", $sformatf("o_tvalid FAILED at vita=%d",actual.vita_time) )
        ignoreNext =1;
        desyncFail=desyncFail+1;
    end
    if(actual.system_ready != expected.system_ready); // `uvm_warning("SCOREBOARD", "system_ready FAILED")
    if(actual.gain_percent != expected.gain_percent ) `uvm_warning("SCOREBOARD", "gain_percent FAILED")

  
  endtask
  
  task rmse_sum;
  
    case(state)
        IDLE: begin
            if(actual.sRun) begin 
                state <= INIT_T;
            end else begin 
                state <= IDLE;
            end    
          end
          
         INIT_T: begin
            if(actual.vita_time>=actual.vita_time_trigger) begin    
                      //  $fdisplay(csv_chirps,"Inicio chirp con f_sample, %d, bandwidth, %d, duration_wave, %d, vita, %d, gain_percent, %d,",actual.f_sample,actual.bandwidth,actual.duration_wave,actual.vita_time,actual.gain_percent);     
                      //  $fdisplay(csv_chirps,"real I, real Q, modelo I, modelo Q, fase modelo");
                        
                state<=ACOM;
            end else if(!actual.sRun || actual.reset) begin
                state<= IDLE;
            end else begin
                state<= INIT_T;
            end
          end
         ACOM: begin
            if(pulse_cont>=actual.duration_wave && actual.sRun) begin 
                state<=ZEROS;                                         // pulse_cont en el primer ciclo de
                                                                      // len_PRI sería vita-vita_trigger,  
            end else if(!actual.sRun || actual.reset) begin           // pero en siguientes ciclos no coincide.
                state <= IDLE;                                        // Es necesario un contador.
            end else begin
                state<= ACOM;
                
            end        
          end
         ZEROS: begin 
            if(pulse_cont>=actual.len_PRI) begin
                state<=ACOM;
                
            end else if(!actual.sRun || actual.reset) begin
                state<= IDLE;
            end else begin
                state<= ZEROS;
                
            end
          end
    endcase
  
    case(state)
        IDLE: begin ; end
        INIT_T: begin  pulse_cont<=0; end
        ACOM: begin pulse_cont<=pulse_cont+1;
            if(actual.o_tvalid) begin
            
                err_I = actual.o_tdataI - expected.o_tdataI;
                err_Q = actual.o_tdataQ - expected.o_tdataQ;
                if( err_I>41 || err_Q>41 || err_I<-41 || err_Q<-41) begin // si el error es más del 0.5%
                    `uvm_info("SCOREBOARD", $sformatf("Readings \n actual.I=%d actual.Q=%d \n expected.I=%d expected.Q=%d \n errI = %d errQ=%d \n at vita: %d", actual.o_tdataI,actual.o_tdataQ,expected.o_tdataI,expected.o_tdataQ,err_I,err_Q,actual.vita_time), UVM_HIGH)
                end
     
              //  `uvm_info("SCOREBOARD", $sformatf("\n [Precalc] com_err_I:%d com_err_Q:%d -- at vita: %d ",com_error_I,com_error_Q,actual.vita_time ), UVM_HIGH)
                com_error_I= com_error_I + ((err_I)**2);
                com_error_Q= com_error_Q + ((err_Q)**2);
           
                valid_samp=valid_samp+1;
                track_peak_error();
                histogram_error(err_I, err_Q);
                     //       $fdisplay(csv_chirps,"%d, %d, %d, %d, %0.12f",actual.o_tdataI,actual.o_tdataQ,expected.o_tdataI,expected.o_tdataQ,$bitstoreal(expected.o_phase));
              //  `uvm_info("SCOREBOARD", $sformatf("\n [Postcalc] com_err_I:%d com_err_Q:%d -- at vita: %d ",com_error_I,com_error_Q,actual.vita_time ), UVM_HIGH)
          
            end
        end
        ZEROS: begin 
            if(pulse_cont>=actual.len_PRI) begin 
                pulse_cont=0;
            end else begin
                pulse_cont=pulse_cont+1; 
            end
        end
    
    endcase
  
  endtask
    task track_peak_error();
    
        if (first_error) begin // inicializa
            max_error_I = err_I;
            min_error_I = err_I;
            max_error_Q = err_Q;
            min_error_Q = err_Q;
            first_error = 0;
        end else begin // almacena error maximo 
            if (err_I > max_error_I) begin 
                max_error_I = err_I;
                if(expected.type_wave==2) begin // si es rampa fija "fase" a 0
                    Imax_phase=0; 
                end else begin
                    Imax_phase=$bitstoreal(expected.o_phase); 
                end
                vita_max_errors[0]=expected.vita_time;
            end
            if (err_I < min_error_I) begin 
                min_error_I = err_I; 
                if(expected.type_wave==2) begin
                    Imin_phase=0;
                end else begin
                    Imin_phase=$bitstoreal(expected.o_phase);
                end
                vita_max_errors[1]=expected.vita_time;
            end
            if (err_Q > max_error_Q) begin 
                max_error_Q = err_Q; 
                if(expected.type_wave==2) begin
                    Qmax_phase=0;
                end else begin
                    Qmax_phase=$bitstoreal(expected.o_phase);
                end
                vita_max_errors[2]=expected.vita_time;
            end
            if (err_Q < min_error_Q) begin 
                min_error_Q = err_Q; 
                if(expected.type_wave==2) begin
                    Qmin_phase=0;
                end else begin
                    Qmin_phase=$bitstoreal(expected.o_phase);
                end
                
                vita_max_errors[3]=expected.vita_time;
            end
        end
    endtask
    
    
    function int get_bin(int error); // index de los bins para el histograma de error
        int idx;
        if (error == 0) begin
            idx = 0;
        end else if (error > 0) begin
            idx = (error + BIN_SIZE - 1) / BIN_SIZE;
        end else begin   
            idx = - ((-error + BIN_SIZE - 1) / BIN_SIZE);
      end
      return idx + MID; // desplaza para centrar 0 en MID
    endfunction
    
    
    // Actualiza histograma y contadores overflow/underflow
    task histogram_error(int err_I, int err_Q);
        int bI = get_bin(err_I);
        int bQ = get_bin(err_Q);
    
      // I
        if (bI < 0) begin
            if(err_I<-82 && err_I>=-163 ) begin
                under1pc_I++;
            end else if(err_I<-163 && err_I>=-245 ) begin
                under2pc_I++;
            end else if(err_I<-245 && err_I>=-327) begin
                under3pc_I++;            
            end else begin
                underflow_I++;
            end
        end else if (bI >= NUM_BINS) begin
            if(err_I>82 && err_I<=163 ) begin
                over1pc_I++;
            end else if(err_I>163 && err_I<=245 ) begin
                over2pc_I++;
            end else if(err_I>245 && err_I<=327) begin
                over3pc_I++;            
            end else begin
                overflow_I++;
            end
        end else begin
            error_histogram_I[bI]++;
                           //    `uvm_info("SCOREBOARD", $sformatf("\n err_I: %0.3d, bI: %0.3d", err_I, bI), UVM_LOW)
        end
      // Q
        if (bQ < 0) begin
            if(err_Q<-82 && err_Q>=-163 ) begin
                under1pc_Q++;
            end else if(err_Q<-163 && err_Q>=-245) begin
                under2pc_Q++;
            end else if(err_Q<-245 && err_Q>=-327) begin
                under3pc_Q++;            
            end else begin
                underflow_Q++;
            end
        end else if (bQ >= NUM_BINS) begin 
        
        
            if(err_Q>82 && err_Q<=163) begin
                over1pc_Q++;
            end else if(err_Q>163 && err_Q<=245) begin
                over2pc_Q++;
            end else if(err_Q>245&& err_Q<=327) begin
                over3pc_Q++;            
            end else begin
                overflow_Q++;
            end  
        end else begin 
            error_histogram_Q[bQ]++;
                             //      `uvm_info("SCOREBOARD", $sformatf("\n err_Q: %0.3d, bQ: %0.3d", err_I, bI), UVM_LOW)
        end
    endtask
    
    
function void extract_phase(uvm_phase phase);
    super.extract_phase(phase);
    `uvm_info("SCOREBOARD", $sformatf("times desync:%d", desyncFail), UVM_LOW)
        `uvm_info("SCOREBOARD", $sformatf("\ cumulative_I  %0d", com_error_I), UVM_HIGH)
        `uvm_info("SCOREBOARD", $sformatf("\ cumulative_Q  %0d", com_error_Q), UVM_HIGH)
    
    rmse_I = $sqrt(real'(com_error_I) / valid_samp);
    rmse_Q = $sqrt(real'(com_error_Q) / valid_samp);

    
    if(Imax_phase>two_pi) begin
        Imax_phase = Imax_phase - two_pi * $floor(Imax_phase / two_pi);
    end
    if(Imin_phase>two_pi) begin
        Imin_phase = Imin_phase - two_pi * $floor(Imin_phase / two_pi);
    end
    if(Qmax_phase>two_pi) begin
        Qmax_phase = Qmax_phase - two_pi * $floor(Qmax_phase / two_pi);
    end
    if(Qmin_phase>two_pi) begin
        Qmin_phase = Qmin_phase - two_pi * $floor(Qmin_phase / two_pi);
    end


    
    `uvm_info("SCOREBOARD", $sformatf("\nRMSE I: %0.3f, RMSE Q: %0.3f, valid samples: %0d", rmse_I, rmse_Q, valid_samp), UVM_LOW)
    `uvm_info("SCOREBOARD", $sformatf(
    "\nError [max I: %0d phase: %0.6f rad time:%d ] | [min I: %0d phase: %0.6f rad time:%d ]\nError [max Q: %0d phase: %0.6f rad time:%d]  | [min Q: %0d phase: %0.6f rad time:%d]",
    max_error_I,Imax_phase,vita_max_errors[0], min_error_I,Imin_phase,vita_max_errors[1], max_error_Q, Qmax_phase,vita_max_errors[2], min_error_Q, Qmin_phase,vita_max_errors[3]), UVM_LOW)
    
// Mostrar histograma de errores con rangos
    `uvm_info("SCOREBOARD", $sformatf(
      "Underflow I:%0d | Underflow Q:%0d",
      underflow_I, underflow_Q
    ), UVM_LOW);
        `uvm_info("SCOREBOARD", $sformatf(
      "under 2 percent I:%0d | under 2 percent Q:%0d",
      under3pc_I, under3pc_Q
    ), UVM_LOW);
        `uvm_info("SCOREBOARD", $sformatf(
      "under 1.5 percent I:%0d | under 1.5 percent Q :%0d",
      under2pc_I, under2pc_Q
    ), UVM_LOW);
        `uvm_info("SCOREBOARD", $sformatf(
      "under 1 percent  I :%0d | under 1 percent Q :%0d",
      under1pc_I, under1pc_Q
    ), UVM_LOW);
    for (int i = 0; i < NUM_BINS; i++) begin
        if (i == MID) begin
        // Bin central == 0
        `uvm_info("SCOREBOARD", $sformatf(
          "Bin %0d [   == 0    ] I:%0d Q:%0d",
          i, error_histogram_I[i], error_histogram_Q[i]
        ), UVM_LOW);
      end else begin
        int bin_idx = (i < MID) ? (MID - i)   // número de bin negativo: 1,2,3...
                             : (i - MID);    // número de bin positivo: 1,2,3...
        int low, high;
        if (i < MID) begin
          low  = - bin_idx * BIN_SIZE;
          high = -((bin_idx - 1) * BIN_SIZE + 1);
        end else begin
          low  = (bin_idx - 1) * BIN_SIZE + 1;
          high = bin_idx * BIN_SIZE;
        end
        `uvm_info("SCOREBOARD", $sformatf(
          "Bin %0d [%4d:%4d] I:%0d Q:%0d",
          i, low, high, error_histogram_I[i], error_histogram_Q[i]
        ), UVM_LOW);
      end
    end
    
            `uvm_info("SCOREBOARD", $sformatf(
      "over 1 percent I :%0d | over 1 percent Q :%0d",
      over1pc_I, over1pc_Q
    ), UVM_LOW);
            `uvm_info("SCOREBOARD", $sformatf(
      "over 1.5 percent I:%0d | over 1.5 percent Q :%0d",
      over2pc_I, over2pc_Q
    ), UVM_LOW);
            `uvm_info("SCOREBOARD", $sformatf(
      "over 2 percent I:%0d | under 2 percent Q:%0d",
      over3pc_I, over3pc_Q
    ), UVM_LOW);

    `uvm_info("SCOREBOARD", $sformatf(
      "Overflow I:%0d | Overflow Q:%0d",
      overflow_I, overflow_Q
    ), UVM_LOW);
   
   
  // $fclose(csv_chirps);
   
   `ifdef CSV
    csv_file = $fopen("resultados.csv", "w");
    if(csv_file) begin
        $fdisplay(csv_file, "rango,I,Q");
        
        $fdisplay(csv_file, "underflow,%0d,%0d", underflow_I, underflow_Q);
        $fdisplay(csv_file, "under 2 percent ,%0d,%0d", under3pc_I, under3pc_Q);
        $fdisplay(csv_file, "under 1.5 percent,%0d,%0d", under2pc_I, under2pc_Q);
        $fdisplay(csv_file, "under 1 percent ,%0d,%0d", under1pc_I, under1pc_Q);
        
        for (int i = 0; i < NUM_BINS; i++) begin
          if (i == MID) begin
            $fdisplay(csv_file, "==0,%0d,%0d", error_histogram_I[i], error_histogram_Q[i]);
          end else begin
            int bin_idx = (i < MID) ? (MID - i) : (i - MID);
            int low, high;
            if (i < MID) begin
              low  = - bin_idx * BIN_SIZE;
              high = -((bin_idx - 1) * BIN_SIZE + 1);
            end else begin
              low  = (bin_idx - 1) * BIN_SIZE + 1;
              high = bin_idx * BIN_SIZE;
            end
            $fdisplay(csv_file, "%0d:%0d,%0d,%0d", low, high, error_histogram_I[i], error_histogram_Q[i]);
          end
        end
        
        $fdisplay(csv_file, "over 1 percent,%0d,%0d", over1pc_I, over1pc_Q);
        $fdisplay(csv_file, "over 1.5 percent,%0d,%0d", over2pc_I, over2pc_Q);
        $fdisplay(csv_file, "over 2 percent,%0d,%0d", over3pc_I, over3pc_Q);
        $fdisplay(csv_file, "overflow,%0d,%0d", overflow_I, overflow_Q);
        $fdisplay(csv_file, "times desync:,%d", desyncFail);
        $fdisplay(csv_file, "RMSE I:, %0.6f, RMSE Q:, %0.6f, valid samples:, %0d", rmse_I, rmse_Q, valid_samp);
        $fdisplay(csv_file, "max eI:, %0d, phase: ,%0.6f, rad time:,%d, min eI:,%0d, phase: ,%0.6f, rad time:,%d, max eQ:, %0d, phase: ,%0.6f, rad time:,%d, min eQ: ,%0d, phase: ,%0.6f, rad time:,%d,",max_error_I,Imax_phase,vita_max_errors[0], min_error_I,Imin_phase,vita_max_errors[1], max_error_Q, Qmax_phase,vita_max_errors[2], min_error_Q, Qmin_phase,vita_max_errors[3]);
        $fclose(csv_file);
        `uvm_info("SCOREBOARD", $sformatf("CSV file with error bins was created"), UVM_LOW);
    end else begin
        `uvm_warning("SCOREBOARD", $sformatf("Could not create csv file"));
    end        
    `endif

    
    endfunction : extract_phase
    

endclass: wave_gen_scoreboard;
`endif