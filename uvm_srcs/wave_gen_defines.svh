`ifndef WAVE_GEN_DEFINES
 `define WAVE_GEN_DEFINES
 
 // Usado como timeout del test o para los cambios de comportamiento en runtime
`define NO_OF_TRANSACTIONS 500000 // Valor por defecto de duración del test

// para el scoreboard
`define CSV // Comentar para no imprimir csv

`define NUM_BINS 81 // Necesita ser impar para que sea simetrico

`define BIN_SIZE 2 // valores por bin
                                    
`endif 