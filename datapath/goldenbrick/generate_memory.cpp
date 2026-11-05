#include <iostream>
#include <fstream>
#include <stdfloat>
#include <bit>
#include <iomanip>
#include <cstdint>
#include <vector>

#include "preprocessing.hpp"


std::vector<std::vector<std::vector<std::float16_t>>> matrix_A_generator (int num_matrices){

    std::vector<std::vector<std::vector<std::float16_t>>> A_matrices(num_matrices);

    for (int i = 0; i < num_matrices; i++){
        
        std::vector<std::vector<std::float16_t>> matrix_A = {
            {f16(1), f16(2), f16(1), f16(2)},
            {f16(2), f16(1), f16(2), f16(1)},
            {f16(1), f16(2), f16(1), f16(2)},
            {f16(2), f16(1), f16(2), f16(1)}
        };

        if (i == num_matrices-1){
            matrix_A = {
                        {f16(1), f16(1), f16(1), f16(1)},
                        {f16(1), f16(1), f16(1), f16(1)},
                        {f16(1), f16(1), f16(1), f16(1)},
                        {f16(1), f16(1), f16(1), f16(1)}
            };          
        }




        A_matrices[i] = matrix_A;

    }

    return A_matrices;

}


std::vector<std::vector<std::vector<std::float16_t>>> matrix_B_generator (int num_matrices){

     std::vector<std::vector<std::vector<std::float16_t>>> B_matrices(num_matrices);

    for (int i = 0; i < num_matrices; i++){
        
        std::vector<std::vector<std::float16_t>> matrix_B = {
            {f16(1), f16(2), f16(1), f16(2)},
            {f16(2), f16(1), f16(2), f16(1)},
            {f16(1), f16(2), f16(1), f16(2)},
            {f16(2), f16(1), f16(2), f16(1)}
        };


        if (i == num_matrices-1){
            matrix_B = {
                        {f16(1), f16(1), f16(1), f16(1)},
                        {f16(1), f16(1), f16(1), f16(1)},
                        {f16(1), f16(1), f16(1), f16(1)},
                        {f16(1), f16(1), f16(1), f16(1)}
            };
        }


        B_matrices[i] = matrix_B;

    }

    return B_matrices;

}


void generate_memory(FUNC_TYPE function, std::vector<std::vector<std::vector<std::float16_t>>> A_matrices,
                        std::vector<std::vector<std::vector<std::float16_t>>> B_matrices, 
                        const std::string sram_a_filename, const std::string sram_b_filename,
                        const int num_matrices, const int mem_size, const bool for_scan_chain){

    // Preprocessing

    if (function == MMUL_FUNC){

        mmul_pad_A_matrices(A_matrices, num_matrices);        
        mmul_pad_B_matrices(B_matrices, num_matrices);

    } else if (function == ELEMENT_FUNC) {

        flip_matrices_vertical(A_matrices, num_matrices);
        flip_matrices_vertical(B_matrices, num_matrices);

    }

    // Write Files

    if (function == MMUL_FUNC || function == ELEMENT_FUNC){
    
        write_matrices_to_file(sram_a_filename, A_matrices, num_matrices, mem_size, for_scan_chain);
        write_matrices_to_file(sram_b_filename, B_matrices, num_matrices, mem_size, for_scan_chain);
    
    } else {

        write_seqa_to_file_hex(sram_a_filename, for_scan_chain);
        write_seqb_to_file_hex(sram_b_filename, for_scan_chain);

    }

};

int main() {

    //////////////////////////////////////////////////////
    //                                                  //
    //      Define params                               //
    //                                                  //
    //////////////////////////////////////////////////////

    FUNC_TYPE function  =   MMUL_FUNC;
    bool for_scan_chain =   true;

    int mem_size = 344;
    int num_mmul_matrices = mem_size / 7;
    int num_elem_matrices = mem_size / 4;
    // 49 mmul/vector
    // 86 element matrices
    // 334 seq

    int num_matrices;
    if (function == MMUL_FUNC){
        num_matrices = num_mmul_matrices;
    } else if (function == ELEMENT_FUNC){
        num_matrices = num_elem_matrices;
    }


    //////////////////////////////////////////////////////
    //                                                  //
    //      Generate Matrices                           //
    //                                                  //
    //////////////////////////////////////////////////////

    std::vector<std::vector<std::vector<std::float16_t>>> A_matrices = matrix_A_generator(num_matrices);
    std::vector<std::vector<std::vector<std::float16_t>>> B_matrices = matrix_B_generator(num_matrices);


    //////////////////////////////////////////////////////
    //                                                  //
    //      Write Files                                 //
    //                                                  //
    //////////////////////////////////////////////////////

    
    if(for_scan_chain) {
        FUNC_TYPE func_types[] = {SEQ_FUNC, MMUL_FUNC, ELEMENT_FUNC};
        for (auto function : func_types) {
        
            const std::string sram_a_filename =     (function == SEQ_FUNC)      ?   "sram_a_seq.hex"    
                                                :   (function == MMUL_FUNC)     ?   "sram_a_mmul.hex"
                                                :   "sram_a_elem.hex"; 

            const std::string sram_b_filename =     (function == SEQ_FUNC)      ?   "sram_b_seq.hex"    
                                                :   (function == MMUL_FUNC)     ?   "sram_b_mmul.hex"
                                                :   "sram_b_elem.hex"; 

            generate_memory(function, A_matrices, B_matrices, sram_a_filename, sram_b_filename, num_matrices, mem_size, for_scan_chain);
        }
    } else {
        const std::string sram_a_filename = "sram_a.hex";
        const std::string sram_b_filename = "sram_b.hex";
        generate_memory(function, A_matrices, B_matrices, sram_a_filename, sram_b_filename, num_matrices, mem_size, for_scan_chain);
    }

    // initialize_c(for_scan_chain, mem_size);


    return 0;
}



