`ifndef WAVE_GEN_CONFIG_TEST
`define WAVE_GEN_CONFIG_TEST

class wave_gen_config_test extends uvm_object;
  `uvm_object_utils(wave_gen_config_test)
	// aquí va definido cuales bit se usarán random y cuales no en cada test
	// Por defecto son todas aleatorias, por lo que lo defino explicitamente para recordarlo.
 // outport
  //bit use_random__o_tready = 1;
  // inport
            /// COMPORTAMIENTOS NO ALEATORIOS VAN EN SECUENCIA 
  // bit use_random__vita_time_trigger = 1; // Se aleatoriza desde dentro de la secuencia 
	// comportamiento para los valores aleatorizados
	logic [1:0] test_mode = 3; // Pensado para implementar todos los tests desde customRandTest
	
	//0: Separado 
	//1: compartido -- necesario escoger en sel.shared_sel -- margenes cercanos
	//2: Secuenciado [JUSTIFICA RUNTIME] -- cada 1/4 del runtime [NO_OF_TRANSACTIONS] cambia rango del selector 
	//3: Aleat_total -- [TEST_OBJETIVO] -- aleatoriza selectores desde test 
	// Por defecto totalmente aleatorizado el test (ignora el resto de config)
	logic test_done = 0; // flag para sincronizar el paro al reloj
	
    typedef struct packed { // crea struct para uso de variables aleatorias 
        // inport
         bit f_sample; 
        
        bit len_PRI;
        bit duration_wave;
        bit type_wave;
    
        bit bandwidth;
        bit f_signal;
        bit t_ramp;
        
        bit gain_percent;
    
       
        bit vita_delay;
        bit reset_delay;  
        bit sRun_delay;   
        bit sRun_drop;    
	
  }rand_ctrl;

  rand_ctrl use_random;
  

  typedef struct packed { // estructura de valores no aleatorizados
    // inport
	logic [31:0] f_sample;
	
    logic [31:0] len_PRI;
    logic [31:0] duration_wave;
    logic [31:0] type_wave;

    logic [31:0] bandwidth;
    logic [31:0] f_signal;
    logic [31:0] t_ramp;
    
    logic [7:0] gain_percent;

    
    
	logic [15:0] vita_delay;  
    logic [31:0] reset_delay; 
    logic [15:0] sRun_delay;  
    logic [7:0] sRun_drop;    
	
  } fixed_value;

 fixed_value fixed;

  
  /*
  //////////////////////////////////////// Totalmente obsoleto
  
  bit use_random__len_PRI = 1;
  bit use_random__duration_wave = 1;
  bit use_random__type_wave = 1;
  
  bit use_random__bandwidth = 1;
  bit use_random__f_signal = 1;
  bit use_random__f_ramp = 1;
  
  
  
  bit use_random__reset_delay = 1;  
  bit use_random__sRun_delay = 1;   
  bit use_random__sRun_drop = 1;    
  
  ////////////////////////////////////////
  */
  
    // Selectores de rangos o comportamientos
  typedef struct packed {
     // modo 1: comparten rangos similares  
	shortint shared_sel;
	// modo 0: selectores separados
	shortint f_sample; 
	
    shortint len_PRI;    
       
    shortint bandwidth;     
    shortint f_signal;      
    shortint t_ramp;    
        
    shortint gain_percent;  
	
    shortint vita_delay;   
	shortint reset_delay;   
    shortint sRun_delay;    
	shortint sRun_drop;  
	  
	   
	
  } selector;

  selector sel;

  
  
  
  
  /*
  ///////////////////////////////////// En proceso de reemplazo
  
  bit shared_freq = 0; //QUEDARÁ OBSOLETO// compartir rangos de frecuencias entre las 3 señales //////////// CAMBIO A USE_SEL 
  //bit use_sel = 0; // 0: Separado 1: compartido 2: Secuenciado [JUSTIFICA RUNTIME] 3: Aleat_total -- [TEST_OBJETIVO]
  
  // 0:
  shortint lenPri_sel = 1; //       [0: [2-199] 1: [200-5999] 2: [6000-32000]] samples
  // duration_wave ahora no tiene constraints para seleccionar
  // shortint type_wave_sel =1;//      [0: [chirp] 1: [tone] 2: [ramp] ] mode NO TIENE SENTIDO SELECCIONAR ALEATORIO PARA FIJARLO.
      
  shortint bandwidth_sel = 0; //    [0: [100e3-50e6]    1: [1e3-100e3]  2: [1-1e3]] Hz
  shortint f_signal_sel = 0; //     [0: [100e3-50e6]    1: [1e3-100e3]  2: [1-1e3]] Hz
  shortint t_ramp_sel = 0; //       [0: [8-1e3]         1: [1e3-5e3]    2: [5e3-50e3]] samples
  
  logic sRun_delay_sel = 2; //      [0: [0]     1: [1-10] 2: [10-40]    3: [40-80]] samples 
  logic vtrigger_delay_sel = 2; //  [0: [0-7]   1: [8-63] 2: [64-127]   3: [128-255]] samples
  logic sRun_freq_sel = 2; //       [0: [256-511] 1: [512-2047] 2: [2048-16383] 3: [16384-65535]] samples  
  
  // 1:
  shortint shared_sel = 0; // 
  */

  //////////////////////////////////


  function new(string name = "wave_gen_seq_config");
    super.new(name);
  endfunction
endclass : wave_gen_config_test

`endif