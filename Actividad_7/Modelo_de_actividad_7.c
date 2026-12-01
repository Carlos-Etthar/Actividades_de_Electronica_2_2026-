#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <time.h>
#include <stdbool.h>

#define NUM_TESTS 100  // Cantidad de combinaciones aleatorias que deseas generar
#define W 16       // Ancho en bits de A y B

void ALU (int ancho, uint8_t sel_fn, uint32_t A, uint32_t B, uint32_t *p_y, bool *p_z);

int main() {
    FILE * lista_aleatorea;
    int i;
    uint8_t sel_fn;     //8 bits porque es el minimo admisible en C
    uint32_t A;
    uint32_t B;
    uint32_t Y;
    bool Z;
    
    // Abrir el archivo de texto donde se guardarán las combinaciones
    lista_aleatorea = fopen("Vectores_7.txt", "w");
    if (lista_aleatorea == NULL) {
        printf("Error al abrir el archivo para escritura.\n");

        return 1;
    }


    // Codigo de semilla para números aleatorios
    srand(time(NULL));

    printf("Generacion de %d vectores de prueba aleatorios para un ANCHO de %d bits...\n", NUM_TESTS, W);

    for (i = 0; i < NUM_TESTS; i++) {
        // sel_fn tomara valores aleatoreos acordes a 4 bits
        sel_fn = rand() % 4;
        
        // A y B tomaran valores aleatoreos acordes al ancho establecido
        A = rand() % (1 << W);
        B = rand() % (1 << W);

        ALU(W, sel_fn, A, B, &Y, &Z);
        
        // Cargo los vectores en formato hexadecimal
        fprintf(lista_aleatorea, "%01X %04X %04X %04X %01X\n", sel_fn, A, B, Y, Z);
    }

    fclose(lista_aleatorea);
    printf("Se creo el archivo:'Vectores_7.txt' \n");

    return 0;
}

void ALU (int ancho, uint8_t sel_fn, uint32_t A, uint32_t B, uint32_t *p_y, bool *p_z) 
{
    uint32_t limitador = (ancho == 32) ? 0xFFFFFFFF : ((1U << ancho) - 1);   //El FFF... es un exadecimal que representan los 32 unos de nuestros 32 bits
    uint32_t y = 0;                                                          // El limitador se utiliza para recortar los valores calculados que superen los 32 bits
                                                                             //El ? con : es un if con else (condicion ? verdadero : falso)
    uint32_t sign_bit = 1U << (ancho - 1);
    int32_t signed_A, signed_B;
    
   switch (sel_fn) {
        case 0x0: //0000
            y = (A + B) & limitador;
            break;
            
        case 0x1: //0001
            y = (A - B) & limitador;
            break;
            
        case 0x2: //0010
        case 0x3: //0011 (001-)
            {
                uint32_t shift_amt = B % ancho;
                y = (A << shift_amt) & limitador;
            }
            break;
            
        case 0x4: //0100
        case 0x5: //0101 (010-)
            y = (signed_A < signed_B) ? 1 : 0;
            break;
            
        case 0x6: //0110
        case 0x7: //0111 (011-)
            y = (A < B) ? 1 : 0;
            break;
            
        case 0x8: //1000
        case 0x9: //1001 (100-)
            y = (A ^ B) & limitador;
            break;
            
        case 0xA: //1010
            {
                uint32_t shift_amt = B % ancho;
                y = (A >> shift_amt) & limitador;
            }
            break;
            
        case 0xB: //1011
            {
                uint32_t shift_amt = B % ancho;
                if (signed_A < 0 && shift_amt > 0) {
                    int32_t temp_s = signed_A >> shift_amt;
                    y = temp_s & limitador;
                } else {
                    y = (A >> shift_amt) & limitador;
                }
            }
            break;
            
        case 0xC: //1100
        case 0xD: //1101 (110-)
            y = (A | B) & limitador;
            break;
            
        case 0xE: //1110
        case 0xF: //1111 (111-)
            y = (A & B) & limitador;
            break;
            
        default:
            y = 0;
            break;
    }

    *p_y = y;
    *p_z = (y == 0) ? 1 : 0;
    
}