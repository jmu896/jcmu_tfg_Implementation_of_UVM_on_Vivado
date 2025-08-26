// Modelo de referencia que lee la configuración de onda en el instante en el que sRun -> 1 
// Para generar una señal  
module refModel ( // VERDADERO MODELO DE REFERENCIA
    // OUTPORT 
    output logic [15:0] o_tdataI,    // salida
    output logic [15:0] o_tdataQ,    // salida
    output logic        o_tvalid,   // valid salida
    output logic [63:0] o_phase,    /////// Salida ficticia para analisis
    output logic        system_ready,
    // INPORT
    input logic        reset,    // 1:reset 0:func normal
    input logic        sClk, // reloj de muestreo 
    input logic [63:0] vita_time, // contador de retardo a generación de señal
    input logic [63:0] vita_time_trigger, // valor que debe alcanzar previo contador - Numero de muestras
    input logic [31:0] len_PRI, // duración total de una generación de señal - Numero de muestras
    input logic [31:0] duration_wave, // duración del pulso en el que genera señal - Numero de muestras
    input logic [2:0]  type_wave, // 0: chirp 1: tono 2: rampa
    input logic        sRun, // 0:stop 1:Run
    input logic [31:0] f_signal, // Frecuencia de tono Hz
    input logic [31:0] f_sample, // Frecuencia de muestreo Hz
    input logic [31:0] bandwidth, // Ancho de banda del chirp Hz
    input logic [31:0] t_ramp, // Duración de la rampa en numero de muestras
    input logic [7:0]  gain_percent
);

    // FSM simple
    typedef enum logic [1:0] { 
       // RESET,
        WAIT_FOR_PARAM,
        WAVE_GEN
    } state_t;

    state_t state; // FSM state register
    int sampleCounter;  // para durationWave y lenPri
    int signalCounter;    // para cada periodo de la señal
    // vuelca lectura de inputs
    logic [2:0] typeWave;
    logic [31:0] lenPRI;
    logic [31:0] durationWave;
    // Datos definidos desde fuera del modulo
    int i_f_signal; 
    int i_f_sample; 
    int i_t_ramp;
    int i_bw;
    int i_gain_percent;
    real signalT; 
    real sampleT; 
    
    real auxSinQ;
    real auxCosI;
    
                                       
    logic [15:0] I;
    logic [15:0] Q;
    
    real r_data;
    parameter real  pi=$acos(-1); 
    
    logic [15:0] gain = 16'd8192;
    real real_gain;

    //  FSM state management
    always_ff @(posedge sClk) begin
        if (reset) begin
            state <= WAIT_FOR_PARAM;
        end else begin
            case(state)
                WAIT_FOR_PARAM: begin
                    if (sRun && (vita_time >= vita_time_trigger) ) begin                   
                        state <= WAVE_GEN;
                    end else begin
                        state <= WAIT_FOR_PARAM;
                    end
                end
                WAVE_GEN: begin
                    if (!sRun) begin 
                        state <= WAIT_FOR_PARAM;
                    end else begin
                        state <= WAVE_GEN; 
                    end
                end
                default: state <= WAIT_FOR_PARAM; 
            endcase
        end
    end

    always_ff @(posedge sClk) begin
        if (reset) begin
            o_tdataI <= 0;
            o_tdataQ <= 0;
            o_tvalid <= 0;
            o_phase <= 0;
            system_ready <= 0;
        end else begin
            o_tdataI <= o_tdataI; // Default 
            o_tdataQ <= o_tdataQ; // Default 
            o_tvalid <= 0;  
            o_phase <= 0;
            system_ready <= 0;
            case(state)

                WAIT_FOR_PARAM: begin
                    
                    sampleCounter<=0;
                    signalCounter<=0;
                    o_tvalid <= 0;
                    o_tdataI <=0;
                    o_tdataQ <=0;
                    o_phase <= 0;
                    system_ready <= 0;
                    if( sRun && (vita_time >= vita_time_trigger)) begin // vuelca parametros de entrada a registros antes de empezar a generar onda cuando vita_time_trigger se alcance
                        system_ready <= 1;
                        typeWave<=type_wave;
                        lenPRI<=len_PRI;
                        durationWave<=duration_wave;
                        o_tvalid <= 0;
                        i_f_signal = f_signal;  
                        i_f_sample = f_sample;
                        i_t_ramp = t_ramp;
                        
                        i_gain_percent = gain_percent;
                        
                        real_gain = (gain) * real'(i_gain_percent)/100;
                        
                        i_bw = bandwidth;
                        signalT = 1/real'(i_f_signal); 
                        sampleT = 1/real'(i_f_sample);
                        if(type_wave==2) begin // arreglo para rampa                       
                            signalT = i_t_ramp * sampleT;                           
                            i_f_signal = 1/real'(signalT);
                            real_gain = (gain-1) * real'(i_gain_percent)/100; // El val max que puede llegar la rampa real es 8191 no 8192
                        end else if (type_wave==0) begin // arreglo para chirp
                            
                            signalT = (duration_wave) * sampleT;  // Un barrido dura un duration_wave entero
                            i_f_signal = 1/sampleT;             // Tomo la periodicidad de la señal como el barrido entero           
                        end
                    
                    end else if(sRun) begin
                        system_ready <= 1;    
                    end
               
                end

                WAVE_GEN: begin
                    o_tvalid <= 1;
                    system_ready <= 1;
                        sampleCounter <= sampleCounter+1;
                        
                        //-------- Verifica que no haya llegado al fin del periodo
                        if(sampleCounter <= durationWave) begin
                            ///////////// Genera la onda  
                            if(typeWave==0) begin // chirp
                                r_data =  pi * (( (i_bw) * (sampleCounter*sampleT) )/(signalT) ) * (sampleCounter*sampleT);
                              //  Q = gain/2 + $sin(r_data) * (gain/2 -1); 
                                auxSinQ=$sin(r_data);
                                auxCosI=$cos(r_data); 
                                Q = auxSinQ * (real_gain);
                                //Q = $rtoi(auxSinQ * (real_gain));
                              //  I = gain/2 + $cos(r_data) * (gain/2 -1);
                                //I = $rtoi(auxCosI * (real_gain));
                                I = auxCosI * (real_gain);                             
                            end else if(typeWave==1) begin // tono
                                r_data=2*pi*sampleCounter * (sampleT*i_f_signal); // fase
                              //  Q = gain/2 + $sin(r_data) * (gain/2 -1);    
                                auxSinQ=$sin(r_data);
                                auxCosI=$cos(r_data);
                                //Q= auxSinQ * (real_gain);
                                /*
                                if(auxSinQ>=0) begin // replica comportamiento asimetrico del cordic, su rango es [-8192~8191]
                                    Q = $rtoi($sin(r_data) * ((gain-1) * real'(i_gain_percent)/100));     
                                end else begin
                                    Q = $rtoi($sin(r_data) * ((gain) * real'(i_gain_percent)/100));
                                end
                                */
                              
                                //Q = $rtoi($sin(r_data) * (gain) * real'(i_gain_percent)/100.0);   
                                 Q = ($sin(r_data) * (gain) * real'(i_gain_percent)/100.0);  
                              //  I = gain/2 + $cos(r_data) * (gain/2 -1);
                               // I= auxCosI * (real_gain);
                                //I = $rtoi($cos(r_data) * (gain) * real'(i_gain_percent)/100.0);
                                I = ($cos(r_data) * (gain) * real'(i_gain_percent)/100.0);
                            end else begin // rampa 
                                r_data = signalCounter * (real_gain) / real'(i_t_ramp-1); // fracción de periodo de la señal actual * ganancia del rango completo                              
                                //r_data = r_data; // ganancia para abarcar el registro completo
                                I = (r_data); // real a logic
                                Q = (r_data); 
                                if(signalCounter < i_t_ramp - 1) begin
                                    signalCounter <= signalCounter+1; 
                                         
                                end else begin
                                    signalCounter<=0; 

                                end
                                
                            end
                         end                 
                        //--------
                        /////////// Actualiza la salida
                        if(sampleCounter<durationWave) begin // si es menor al duration_wave leido antes, pasa dato
                            o_tdataI <= I;
                            o_tdataQ <= Q;                            
                            o_tvalid <= 1;   
                            o_phase <= $realtobits(r_data);                                                                           
                        end else begin // si sobrepasa duration_wave, vuelca 0 a la salida 
                            o_tdataI <= 0;                           
                            o_tdataQ <= 0;                           
                            o_tvalid <= 1;
                            o_phase <= 0;
                            signalCounter <=0;   
                        end 
                             
                        //////////////// Verifica que no haya pasado lenPRI  
                        if (sampleCounter > lenPRI - 2 ) begin
                            sampleCounter<=0;
                            signalCounter<=0;                      
                        end                        
                end
            endcase
        end
    end
    
    
endmodule