`timescale 1ns / 1ps

// ---------------------------------------------------------------- modulo_1: Generador de señales ---------------------------------------------------------------------
module modulo_1(
    input wire clk,
    input wire reset,   
    input wire [31:0] len_PRI,        // Número de muestras
    input wire [31:0] duration_wave,  // Número de muestras duración
    input wire [2:0] type_wave,       // 0->CHIRP / 1->TONO / 2->RAMPA
    input wire [31:0] Fs,             // Frecuencia de muestreo Hz
    input wire [31:0] bandwidth,      // Bandwidth Hz
    input wire [31:0] freq_tone,      // Frecuencia tono Hz
    input wire [31:0] ramp_period,    // Período rampa (muestras)
    input wire run_stop,        // 0->STOP / 1->RUN
    input wire o_tready,              // ready para enviar 
    input wire [7:0] gain_percent,
    output reg [31:0] o_tdata,
    output reg o_tvalid               // valid salida
);
    localparam [47:0] TWO_PI_C = 48'd221689031379029;
    localparam [47:0] half_range_C = 48'h800000000000; 
    
    localparam [31:0] TWO_PI_T = 32'd3373259426;
    localparam [31:0] half_range_T = 32'h80000000;

    parameter [1:0] RESET = 2'b00, IDLE = 2'b01, ASIGNAR = 2'b10, GENERAR = 2'b11;
    parameter [2:0] CHIRP = 3'b000, TONE = 3'b001, RAMP = 3'b010;

    reg [1:0] estado_actual, estado_siguiente;
    reg [15:0] temporizador1;
    reg [15:0] temporizador2;
    reg valid;

    reg [95:0] chirp_phase_inc;   
    reg [95:0] chirp_freq_slope;   
    reg [63:0] tone_phase_inc;
    reg [63:0] ramp_phase_inc;

    reg [31:0] phase_acc_R; 
    reg [31:0] next_phase_ramp;
    
    reg [95:0] phase_mult_C;
    reg signed [95:0] phase_acc_96_C;
    reg signed [95:0] temp_C; 
    reg [47:0] phase_acc_C; 
    reg signed [47:0] cordic_phase_C;

    reg [63:0] phase_mult_T;
    reg signed [63:0] phase_acc_64_T;
    reg signed [63:0] temp_T; 
    reg [31:0] phase_acc_T; 
    reg signed [31:0] cordic_phase_T;

    reg signed [15:0] I_s, Q_s;
    reg [15:0] I_unscaled, Q_unscaled;
    reg signed [31:0] I_mult, Q_mult;
    reg [2:0] type_wave_legado;
    
    // Señales para CORDIC CHIRP
    wire [31:0] cordic_dout_C;
    reg cordic_phase_tvalid_C;
    wire cordic_sincos_tvalid_C;
    wire signed [15:0] cordic_cos_C = cordic_dout_C[15:0];
    wire signed [15:0] cordic_sin_C = cordic_dout_C[31:16];
    
    // Instancia del IP CORDIC
    cordic_0 cordic_inst_C (
        .aclk(clk),
        .aresetn(run_stop),
        .s_axis_phase_tvalid(cordic_phase_tvalid_C),
        .s_axis_phase_tdata(cordic_phase_C),
        .m_axis_dout_tvalid(cordic_sincos_tvalid_C),
        .m_axis_dout_tdata(cordic_dout_C)
    );
    
    // Señales para CORDIC TONO
    wire [31:0] cordic_dout_T;
    reg cordic_phase_tvalid_T;
    wire cordic_sincos_tvalid_T;
    wire signed [15:0] cordic_cos_T = cordic_dout_T[15:0];
    wire signed [15:0] cordic_sin_T = cordic_dout_T[31:16];

    // Instancia del IP CORDIC
    cordic_1 cordic_inst_T (
        .aclk(clk),
        .aresetn(run_stop),
        .s_axis_phase_tvalid(cordic_phase_tvalid_T),
        .s_axis_phase_tdata(cordic_phase_T),
        .m_axis_dout_tvalid(cordic_sincos_tvalid_T),
        .m_axis_dout_tdata(cordic_dout_T)
    );

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            estado_actual <= RESET;
            temporizador1 <= 0;
            temporizador2 <= 0;
            chirp_phase_inc <= 0;
            chirp_freq_slope <= 0;
            tone_phase_inc <= 0;
            ramp_phase_inc <= 0;
            next_phase_ramp <= 0;
            phase_acc_R <= 0;
            phase_acc_T <= 0;
            phase_acc_C <= 0;
            I_s <= 0;
            Q_s <= 0;
            o_tvalid <= 0;
            cordic_phase_tvalid_C <= 0;
            cordic_phase_C <= 0;   
            phase_mult_C <= 0;
            phase_acc_96_C <= 0;
            temp_C <= 0;     
            cordic_phase_tvalid_T <= 0;
            cordic_phase_T <= 0;   
            phase_mult_T <= 0;
            phase_acc_64_T <= 0;
            temp_T <= 0; 
            valid <= 0; 
            
        end else begin
            estado_actual <= estado_siguiente;

            case (estado_actual)
                RESET: begin
                    estado_actual <= IDLE;
                    temporizador1 <= 0;
                    temporizador2 <= 0;
                    chirp_phase_inc <= 0;
                    chirp_freq_slope <= 0;
                    tone_phase_inc <= 0;
                    ramp_phase_inc <= 0;
                    next_phase_ramp <= 0;
                    phase_acc_R <= 0;
                    phase_acc_T <= 0;
                    phase_acc_C <= 0;
                    I_s <= 0;
                    Q_s <= 0;
                    o_tvalid <= 0;
                    cordic_phase_tvalid_C <= 0;
                    cordic_phase_C <= 0;   
                    phase_mult_C <= 0;
                    phase_acc_96_C <= 0;
                    temp_C <= 0;     
                    cordic_phase_tvalid_T <= 0;
                    cordic_phase_T <= 0;   
                    phase_mult_T <= 0;
                    phase_acc_64_T <= 0;
                    temp_T <= 0;    
                    valid <= 0;     
                    I_unscaled <= 0;
                    Q_unscaled <= 0;
                    I_mult <= 0;
                    Q_mult <= 0;  
                end
                
                IDLE: begin
                    o_tvalid <= 0;
                    o_tdata <= 0;
                    cordic_phase_tvalid_T <= 0;
                    cordic_phase_tvalid_C <= 0;
                end
                
                ASIGNAR: begin
                    if (run_stop != 0) begin
                        case (type_wave)
                            CHIRP: begin
                                chirp_phase_inc  <= (bandwidth * (1 << 48)) / (2 * duration_wave * Fs);
                                chirp_freq_slope <= (bandwidth * (1 << 48)) / (duration_wave * Fs);     
                            end
                            TONE: begin
                                tone_phase_inc <= (freq_tone * (1 << 32)) / Fs;
                            end
                            RAMP: begin
                                ramp_phase_inc <= ((1 << 32) -1 )/ (ramp_period-1);
                            end
                        endcase
                        valid <= 0;
                        o_tdata <= 0;
                        temporizador1 <= 0;
                        temporizador2 <= 0;
                        phase_acc_R <= 0;
                        phase_acc_T <= 0;
                        phase_acc_C <= 0;
                        type_wave_legado <= type_wave;
                        cordic_phase_tvalid_C <= 0;
                        cordic_phase_tvalid_T <= 0;
                        next_phase_ramp <= 0;
                        phase_mult_T <= 0;
                        phase_acc_64_T <= 0;
                        temp_T <= 0;  
                        phase_mult_C <= 0;
                        phase_acc_96_C <= 0;
                        temp_C <= 0;  
                        valid <= 0; 
                        I_unscaled <= 0;
                        Q_unscaled <= 0;
                        I_mult <= 0;
                        Q_mult <= 0;  
                    end
                end
                
                GENERAR: begin
                    if (run_stop == 0) begin
                        valid <= 0;
                        cordic_phase_tvalid_C <= 0;
                        cordic_phase_tvalid_T <= 0;
                    end else begin
                        case (type_wave_legado)
                            CHIRP: begin
                                if (o_tready == 1) begin
                                    if (temporizador1 < duration_wave) begin                                 
                                        phase_acc_C <= phase_acc_C +  chirp_phase_inc + (chirp_freq_slope * temporizador1);
                                        if (phase_acc_C < half_range_C) begin
                                            phase_mult_C = phase_acc_C * TWO_PI_C;
                                            cordic_phase_C = phase_mult_C[95:48];
                                        end else begin
                                            phase_acc_96_C = {1'b0, phase_acc_C};
                                            temp_C = phase_acc_96_C - 96'd281474976710656;
                                            phase_mult_C = temp_C * TWO_PI_C;
                                            cordic_phase_C = phase_mult_C[95:48];
                                        end
                                        cordic_phase_tvalid_C <= 1;
                                    end else if (temporizador1 >= duration_wave && temporizador1 < len_PRI-1) begin 
                                        cordic_phase_tvalid_C <= 1;
                                        
                                    end else if (temporizador1 == len_PRI-1) begin 
                                        phase_acc_C <= 0;
                                        I_unscaled <= 0;
                                        Q_unscaled <= 0;
                                        I_mult <= 0;
                                        Q_mult <= 0;  
                                        cordic_phase_tvalid_C <= 1;
                                    end
                                end else if (o_tready != 1) begin
                                    cordic_phase_tvalid_C <= 0;
                                end
                                
                                if (cordic_sincos_tvalid_C == 1) begin
                                    if (temporizador2 < duration_wave) begin 
                                        I_unscaled = cordic_cos_C >>> 1;
                                        Q_unscaled = cordic_sin_C >>> 1;
                                        
                                        I_mult = $signed(I_unscaled) * $signed(gain_percent);
                                        Q_mult = $signed(Q_unscaled) * $signed(gain_percent);
                                        
                                        I_s = I_mult / 100;
                                        Q_s = Q_mult / 100;
                                        
                                        valid=1;
                                        temporizador2 <= temporizador2 +1;
                                    end else if (temporizador2 >= duration_wave && temporizador2 < len_PRI-1) begin
                                        I_s = 0;
                                        Q_s = 0;
                                        valid=1;
                                        temporizador2 <= temporizador2 +1; 
                                    end else if (temporizador2 == len_PRI-1) begin
                                        I_s <= 0;
                                        Q_s <= 0;
                                        valid<=1;
                                        temporizador2 <= 0;
                                    end else begin
                                        I_s = 0;
                                        Q_s = 0;
                                        valid=0;
                                        temporizador2 <= 0;
                                    end
                                end else begin
                                    I_s = 0;
                                    Q_s = 0;
                                    valid=0;            
                                end
                            end
                            
                            TONE: begin
                                if (o_tready == 1) begin
                                    if (temporizador1 < duration_wave) begin                                 
                                        phase_acc_T <= phase_acc_T + tone_phase_inc;
                                        if (phase_acc_T < half_range_T) begin
                                            phase_mult_T = phase_acc_T * TWO_PI_T;
                                            cordic_phase_T = phase_mult_T[63:32];
                                        end else begin
                                            phase_acc_64_T = {1'b0, phase_acc_T}; // extensión a 64 bits sin signo
                                            temp_T = phase_acc_64_T - 64'd4294967296; // resta 2^32
                                            phase_mult_T = temp_T * TWO_PI_T;
                                            cordic_phase_T = phase_mult_T[63:32];
                                        end
                                        cordic_phase_tvalid_T <= 1;
                                    end else if (temporizador1 >= duration_wave && temporizador1 < len_PRI-1) begin 
                                        cordic_phase_tvalid_T <= 1;
                                    end else if (temporizador1 == len_PRI-1) begin 
                                        phase_acc_T <= 0;
                                        I_unscaled <= 0;
                                        Q_unscaled <= 0;
                                        I_mult <= 0;
                                        Q_mult <= 0;  
                                        cordic_phase_tvalid_T <= 1;
                                    end
                                end else if (o_tready != 1) begin
                                    cordic_phase_tvalid_T <= 0;
                                end
                                
                                if (cordic_sincos_tvalid_T == 1) begin
                                    if (temporizador2 < duration_wave) begin 
                                        I_unscaled = cordic_cos_T >>> 1;
                                        Q_unscaled = cordic_sin_T >>> 1;
                                        
                                        I_mult = $signed(I_unscaled) * $signed(gain_percent);
                                        Q_mult = $signed(Q_unscaled) * $signed(gain_percent);
                                        
                                        I_s = I_mult / 100;
                                        Q_s = Q_mult / 100;
                                        
                                        valid=1;
                                        temporizador2 <= temporizador2 +1;
                                    end else if (temporizador2 >= duration_wave && temporizador2 < len_PRI-1) begin
                                        I_s = 0;
                                        Q_s = 0;
                                        valid=1;
                                        temporizador2 <= temporizador2 +1; 
                                    end else if (temporizador2 == len_PRI-1) begin
                                        I_s <= 0;
                                        Q_s <= 0;
                                        valid<=1;
                                        temporizador2 <= 0;
                                    end else begin
                                        I_s = 0;
                                        Q_s = 0;
                                        valid=0;
                                        temporizador2 <= 0;
                                    end
                                end else begin
                                    I_s = 0;
                                    Q_s = 0;
                                    valid=0;            
                                end
                            end
                            
                            RAMP: begin
                                if (o_tready == 1) begin
                                    if (temporizador1 < duration_wave) begin
                                        next_phase_ramp<=phase_acc_R + ramp_phase_inc + ramp_phase_inc;   
                                        if (next_phase_ramp >= phase_acc_R) begin
                                            phase_acc_R <= phase_acc_R + ramp_phase_inc;
                                        end else begin
                                            phase_acc_R <= 32'h00000000;
                                        end
                                        I_unscaled = phase_acc_R[31:16] >> 3;
                                        Q_unscaled = phase_acc_R[31:16] >> 3;
                                        
                                        I_mult = $signed(I_unscaled) * $signed(gain_percent);
                                        Q_mult = $signed(Q_unscaled) * $signed(gain_percent);
                                        
                                        I_s = I_mult / 100;
                                        Q_s = Q_mult / 100;
                                        
                                        valid = 1;
                                    end else if (temporizador1 >= duration_wave && temporizador1 < len_PRI-1) begin
                                        I_s = 0;
                                        Q_s = 0;
                                        valid = 1;
                                    end else if (temporizador1 == len_PRI-1) begin 
                                        phase_acc_R <= 0;
                                        I_unscaled <= 0;
                                        Q_unscaled <= 0;
                                        I_mult <= 0;
                                        Q_mult <= 0;  
                                        I_s <= 0;
                                        Q_s <= 0;
                                    end else begin
                                        I_s = 0;
                                        Q_s = 0;
                                        valid = 0;
                                        end    
                                end else begin
                                    I_s = 0;
                                    Q_s = 0;
                                    valid = 0;
                                end

                            end
                        endcase
                        
                        if (o_tready == 1) begin
                            if (temporizador1 < len_PRI-1) begin    
                                temporizador1 <= temporizador1 + 1;
                            end else begin
                                temporizador1 <= 0;
                                phase_acc_C <= 0;
                                phase_acc_T <= 0;
                                phase_acc_R <= 0;
                                next_phase_ramp <= 0;
                            end
                        end
                        o_tdata <= {I_s, Q_s};
                        o_tvalid <= valid;
                    end
                    end               
            endcase
        end
end

 // Lógica del próximo estado
    always @(*) begin
        case (estado_actual)
            RESET: estado_siguiente = IDLE;  
            IDLE: estado_siguiente = (run_stop == 1) ? ASIGNAR : IDLE;
            ASIGNAR: estado_siguiente = (run_stop == 1) ? GENERAR : IDLE;
            GENERAR: begin
                if (run_stop == 0) begin
                    estado_siguiente = IDLE;
                end               
            end     
            default: estado_siguiente = RESET;
        endcase
    end
endmodule

//------------------------------------------------------------------splitter----------------------------------------------------------------------------------
module fifo_to_iq_splitter (
    input wire clk,
    input wire reset,
    input wire [31:0] s_axis_tdata,
    input wire s_axis_tvalid,
    input wire dac_ready,
    input wire run_SPL,
    output reg valid_out,
    output wire s_axis_tready,
    output reg [15:0] dac_i,
    output reg [15:0] dac_q
);
    assign s_axis_tready = run_SPL & dac_ready;

    // Separar datos I y Q cuando llegan
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            dac_i <= 16'd0;
            dac_q <= 16'd0;
            valid_out<= 0;
        end else if (s_axis_tvalid==1 && dac_ready==1 && run_SPL==1) begin
            dac_i <= s_axis_tdata[31:16];
            dac_q <= s_axis_tdata[15:0];    
            valid_out<= 1;
        end else begin
            valid_out<= 0;
        end
    end

endmodule

//------------------------------------------------------------------Time control----------------------------------------------------------------------------------
module t_control (
    input  wire        clk,
    input  wire        reset,           
    input  wire        run_stop_ext,    
    input  wire [63:0] vita_trigger_time, 
    input  wire  [63:0] vita_time, 
    output reg         run_stop,    
    output reg         run_SPL     
);
    reg triggered;
    
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            run_stop    <= 0;
            run_SPL    <= 0;
            triggered   <= 0;
        end else begin
            // Comprobamos condición inicial
            if (triggered == 0 && run_stop_ext ==1) begin
                run_stop   <= 1;
                triggered  <= 1;
            end else if (run_stop_ext ==0) begin
                run_stop <= 0;
                run_SPL <= 0;
                triggered  <= 0;
            end
            if (triggered== 1 && (vita_time == vita_trigger_time)) begin
                run_SPL <= 1;
            end
        end
    end
endmodule

// ----------------------------------------------------------------------- top_level: Instancia todo junto --------------------------------------------------------
module top_level (
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] len_PRI,
    input  wire [31:0] duration_wave,
    input  wire [2:0]  type_wave,
    input  wire [31:0] Fs,
    input  wire [31:0] bandwidth,
    input  wire [31:0] freq_tone,
    input  wire [31:0] ramp_period,
    input  wire run_stop_ext,
    input wire dac_ready,
    input  wire [63:0] vita_trigger_time,
    input  wire  [63:0] vita_time, 
    input wire [7:0] gain_percent,
    output wire system_ready,
    output wire valid_out,
    output wire [15:0] dac_i,
    output wire [15:0] dac_q
);
    // Señales entre módulos
    wire [31:0] o_tdata;
    wire        o_tvalid;
    wire        o_tready;
    wire        prog_full;
    wire        run_stop;
    wire        run_SPL;
    
    wire        fifo_m_axis_tvalid;
    wire        fifo_m_axis_tready;
    wire [31:0] fifo_m_axis_tdata;  
    
    assign system_ready = fifo_m_axis_tvalid;

    // Instancia del módulo generador
    modulo_1 generador (
        .clk(clk),
        .reset(reset),
        .len_PRI(len_PRI),
        .duration_wave(duration_wave),
        .type_wave(type_wave),
        .Fs(Fs),
        .bandwidth(bandwidth),
        .freq_tone(freq_tone),
        .ramp_period(ramp_period),
        .run_stop(run_stop),
        .o_tready(!prog_full),
        .o_tdata(o_tdata),
        .o_tvalid(o_tvalid),
        .gain_percent(gain_percent)
    );

    axis_data_fifo_0 fifo_inst (
          .s_axis_aresetn(run_stop),
          .s_axis_aclk(clk),
          .s_axis_tvalid(o_tvalid),
          .s_axis_tready(o_tready),      
          .s_axis_tdata(o_tdata),
          .m_axis_tvalid(fifo_m_axis_tvalid),
          .m_axis_tready(fifo_m_axis_tready),
          .m_axis_tdata(fifo_m_axis_tdata),
          .prog_full(prog_full)
    );

    fifo_to_iq_splitter splitter (
        .clk(clk),         
        .reset(reset),
        .s_axis_tdata(fifo_m_axis_tdata),
        .s_axis_tvalid(fifo_m_axis_tvalid),
        .s_axis_tready(fifo_m_axis_tready),
        .dac_ready(dac_ready),
        .valid_out(valid_out),
        .dac_i(dac_i),
        .dac_q(dac_q),
        .run_SPL(run_SPL)
    );
    
    t_control tiempos (
        .clk(clk),
        .reset(reset),       
        .run_stop_ext(run_stop_ext),     
        .vita_trigger_time(vita_trigger_time), 
        .vita_time(vita_time),     
        .run_stop(run_stop),  
        .run_SPL(run_SPL)     
    );

endmodule