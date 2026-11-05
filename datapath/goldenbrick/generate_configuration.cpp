#include <iostream>
#include <cstdint>
#include <stdfloat>
#include <bitset>
#include <bit>
#include <cstring>

#include "packet.hpp"


void print_pe_packet(Op op, 
                    Direction a_dir, 
                    Direction b_dir, 
                    bool use_original_values,
                    bool use_immediate,
                    std::float16_t immediate,
                    bool for_scan_chain = false){
    
    if (!for_scan_chain){

        std::cout << "input_packet_type="           << 0                                        << "     ";
        std::cout << "overwritten_packet_type="     << 1                                        << "     ";
        std::cout << "reserved="                    << printZeroes(5)                           << "     ";
        std::cout << "op="                          << getBits<3, int>(op)                      << "     ";
        std::cout << "a_dir="                       << getBits<2, int>(a_dir)                   << "     ";
        std::cout << "b_dir="                       << getBits<2, int>(b_dir)                   << "     ";
        std::cout << "use_original_values="         << use_original_values                      << "     ";
        std::cout << "use_immediate="               << use_immediate                            << "     ";
        std::cout << "immediate="               << getBits<16>(immediate)                   << "     "; 
    
        std::cout << "prev_accum="                  << printZeroes(16)                          << "     ";
        std::cout << "prev_result="                 << printZeroes(16)                          << "     ";
    
        std::cout << "selected_a="                  << printZeroes(16)                          << "     ";
        std::cout << "selected_b="                  << printZeroes(16)                          << "     ";
    
        std::cout << "\n";
    } else {

        std::cout <<  0                     ;
        std::cout <<  1                     ;
        std::cout <<  printZeroes(5)        ;
        std::cout <<  getBits<3, int>(op)   ;
        std::cout <<  getBits<2, int>(a_dir);
        std::cout <<  getBits<2, int>(b_dir);
        std::cout <<  use_original_values   ;
        std::cout <<  use_immediate         ;
        std::cout << getBits<16>(immediate); 

        std::cout << "\n";
    
    
        std::cout << printZeroes(16);
        std::cout << printZeroes(16);
    
        std::cout << "\n";

        std::cout << printZeroes(16);
        std::cout << printZeroes(16);
    
        std::cout << "\n";

    }
}


void print_controller_packet(FUNC_TYPE func_type, bool for_scan_chain = false){

    if (!for_scan_chain){

        std::cout << "input_packet_type="           << 1                            << "     ";
        std::cout << "overwritten_packet_type="     << 0                            << "     ";
        std::cout << "done="                        << 0                            << "     ";
        std::cout << "reset_asserted="              << 0                            << "     ";
        std::cout << "func_type="                   << getBits<2, int>(func_type)   << "     ";
        std::cout << "state="                       << printZeroes(3)               << "     ";

        if (func_type == MMUL_FUNC || func_type == ELEMENT_FUNC){
            std::cout << "target="                  << printZeroes(4)               << "     ";
        } else {
            std::cout << "target="                  << "0101"                       << "     "; 
        }
    
        if (func_type == MMUL_FUNC || func_type == ELEMENT_FUNC){
            std::cout << "seq_write_only_target="   << printZeroes(4)               << "     ";
        } else {
            std::cout << "seq_write_only_target="   << "0111"                       << "     ";
        }
        
        std::cout << "count="                       << printZeroes(4)               << "     ";
        std::cout << "is_writeback="                << printZeroes(1)               << "     ";

        std::cout << "reserved1="                   << printZeroes(10)              << "     ";
    
    
    
        std::cout << "memory_write="                << 0                            << "     "; 
        std::cout << "write_address="               << printZeroes(9)               << "     "; 
        std::cout << "memory_read="                 << 0                            << "     "; 
        std::cout << "read_address="                << printZeroes(9)               << "     ";   
        std::cout << "pe_read="                     << 0                            << "     ";
    
    
        std::cout << "reserved2="                   << printZeroes(43);
    
        std::cout << "\n";


    } else {

        std::cout   << 1;                   // input_packet_type
        std::cout   << 0;                   // overwritten_packet_type
        std::cout   << 0;                   // done
        std::cout   << 0;                   // reset_asserted
        std::cout   << getBits<2, int>(func_type); // func_type
        std::cout   << printZeroes(3);       // state

        if (func_type == MMUL_FUNC || func_type == ELEMENT_FUNC){
            std::cout << printZeroes(4);    // target
        } else {
            std::cout << "0101";            // target
        }
    
        if (func_type == MMUL_FUNC || func_type == ELEMENT_FUNC){
            std::cout << printZeroes(4);    // seq_write_only_target
        } else { 
            std::cout << "0001";            // seq_write_only_target
        }
        
        std::cout << printZeroes(4);        // count
        std::cout << printZeroes(1);        // is_writeback
        
        std::cout << printZeroes(10);        // reserved1
    
        std::cout << "\n";
    
        std::cout << 0;                     // memory_write
        std::cout << printZeroes(9);        // write_address
        std::cout << 0;                     // memory_read
        std::cout << printZeroes(9);        // read_address
        std::cout << 0;                     // pe_read
        std::cout << printZeroes(11);       // reserved2

        std::cout << "\n";

        std::cout << printZeroes(32);       // reserved2
    
        std::cout << "\n";


    }
}


struct pe_config{
    Op op;
    Direction a_dir;
    Direction b_dir;
    bool use_original_values;
    bool use_immediate;
    std::float16_t immediate; 
};



void custom_pe_config(pe_config (&PE_array)[4][4]){
 
    // Row 0 DONE
    PE_array[0][0] = {LSR,          NORTH,  WEST,   false,  true,   f16_bits(0x0001)    }; // Immediate gets manually overwritten to be LSR 1
    PE_array[0][1] = {MAX,          WEST,   NORTH,  false,  true,   f16(4)              }; // MAX{West, 4f}
    PE_array[0][2] = {SUB,          WEST,   EAST,   false,  false,  f16(0)              }; // WEST - EAST
    PE_array[0][3] = {IMMEDIATE,    EAST,   NORTH,  false,  true,   f16(1)              }; // IMM {1f}
    
   
    // Row 1 DONE
    PE_array[1][0] = {ADD,          SOUTH,  NORTH,  false,  true,   f16(1)              };
    PE_array[1][1] = {MUL,          WEST,   EAST,   false,  true,   f16(5)              };
    PE_array[1][2] = {ADD,          NORTH,  EAST,   false,  true,   f16(0)              };
    PE_array[1][3] = {ADD,          WEST,   NORTH,  false,  true,   f16(0)              };


    // Row 2 
    PE_array[2][0] = {XOR,          WEST,   SOUTH,  false,  true,   f16(50)             };
    PE_array[2][1] = {ADD,          NORTH,  WEST,   false,  true,   f16(0)              };
    PE_array[2][2] = {ADD,          WEST,   WEST,   false,  true,   f16(0)              };
    PE_array[2][3] = {MAX,          WEST,   NORTH,  false,  false,  f16(0)              };


    // Row 3
    PE_array[3][0] = {XOR,          NORTH,  NORTH,  false,  false,  f16(0)              };
    PE_array[3][1] = {XOR,          EAST,   EAST,   false,  true,   f16(0)              };
    PE_array[3][2] = {XOR,          EAST,   EAST,   false,  true,   f16(0)              };
    PE_array[3][3] = {ADD,          NORTH,  EAST,   false,  true,   f16(0)              };
}


int main(int argc, char *argv[]){

    FUNC_TYPE function = MMUL_FUNC;
    bool for_scan_chain = false;
    
    // print controller packet
    print_controller_packet(function, for_scan_chain);

    // Create PE_array 
    pe_config PE_array[4][4];
    int N = 4;

    if (function == MMUL_FUNC || function == ELEMENT_FUNC){ // func_type == 1 implies matrix ops
        for(int row = 0; row < 4; row++){
            for (int col = 0; col < 4; col++){
                
                if (function == MMUL_FUNC){   
                    PE_array[row][col].op                     = MAC; 
                    PE_array[row][col].a_dir                  = NORTH;
                    PE_array[row][col].b_dir                  = NORTH;
                    PE_array[row][col].use_original_values    = 1;
                    PE_array[row][col].use_immediate          = 0;
                    PE_array[row][col].immediate              = f16(10);
                } else {
                    PE_array[row][col].op                     = ADD; 
                    PE_array[row][col].a_dir                  = NORTH;
                    PE_array[row][col].b_dir                  = NORTH;
                    PE_array[row][col].use_original_values    = 1;
                    PE_array[row][col].use_immediate          = 0;
                    PE_array[row][col].immediate              = f16(10);
                }
            }
        }
    } else {
        custom_pe_config(PE_array);
    }

    // print pe_array
    for (int row = N-1; row >= 0; row--) {
        if (row % 2 == 0) { // even row snakes to the right (therefore back snake to the left)

            for(int col = N-1; col >= 0; col--){
                // std::cout << "PE_array[" << row << "][" << col << "]\n";
                //std::cout << row << " " << col << " ";
                print_pe_packet(
                    PE_array[row][col].op,
                    PE_array[row][col].a_dir,
                    PE_array[row][col].b_dir,
                    PE_array[row][col].use_original_values,
                    PE_array[row][col].use_immediate,
                    PE_array[row][col].immediate,
                    for_scan_chain
                );
            }

        } else {

            for(int col = 0; col < N; col++){
                //std::cout << "PE_array[" << row << "][" << col << "]\n";
                //std::cout << row << " " << col << " ";
                print_pe_packet(
                    PE_array[row][col].op,
                    PE_array[row][col].a_dir,
                    PE_array[row][col].b_dir,
                    PE_array[row][col].use_original_values,
                    PE_array[row][col].use_immediate,
                    PE_array[row][col].immediate,
                    for_scan_chain
                );
            }

        }
    }   

}



