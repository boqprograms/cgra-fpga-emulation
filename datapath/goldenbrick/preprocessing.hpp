#ifndef PREPROCESSING_HPP
#define PREPROCESSING_HPP


//////////////////////////////////////////////////////
//                                                  //
//      Global Use                                  //
//                                                  //
//////////////////////////////////////////////////////


enum FUNC_TYPE {
    SEQ_FUNC,
    MMUL_FUNC,
    ELEMENT_FUNC
};

auto f16 = [](float x){ return std::float16_t(x); };

std::string print_zeroes(size_t n) {
    return std::string(n, '0');
}


//////////////////////////////////////////////////////
//                                                  //
//      MMUL Preprocessing                          //
//                                                  //
//////////////////////////////////////////////////////


std::vector<std::vector<std::float16_t>> transpose_matrix(const std::vector<std::vector<std::float16_t>>& m) {
    int rows = m.size();
    int cols = m[0].size();

    std::vector<std::vector<std::float16_t>> result(cols, std::vector<std::float16_t>(rows));

    for (int row = 0; row < rows; row++) {
        for (int col = 0; col < cols; col++) {
            result[col][row] = m[row][col];
        }
    }

    return result;
}

void mmul_pad_matrix_A(std::vector<std::vector<std::float16_t>>& m) { // assumes square matrix input
    int rows = m.size();
    //int original_cols = m[0].size();
    int total_cols = 2*rows-1;

    for (int row = 0; row < rows; row++) {

        for (int front_pad = 0; front_pad < row; front_pad++) {
            m[row].insert(m[row].begin(), 0);
        }

        int current_cols = m[row].size();
        for (int back_pad = 0; back_pad < total_cols - current_cols; back_pad++) {
            m[row].push_back(0);
        }
    }

    m = transpose_matrix(m);

}

void mmul_pad_A_matrices(std::vector<std::vector<std::vector<std::float16_t>>> &A_matrices, const int num_matrices) {
    for (int i = 0; i < num_matrices; i++) {
        mmul_pad_matrix_A(A_matrices[i]);
    }
}

std::vector<std::vector<std::float16_t>> mmul_pad_matrix_B(const std::vector<std::vector<std::float16_t>>& m) {
    int N = m.size();  // assume square N×N

    std::vector<std::vector<std::float16_t>> out(2 * N - 1, std::vector<std::float16_t>(N, 0));

    for (int r = 0; r < 2 * N - 1; r++) {
        for (int c = 0; c < N; c++) {

            int src_row = r - c;

            if (src_row >= 0 && src_row < N) {
                out[r][c] = m[src_row][c];
            }
        }
    }

    return out;
}

void mmul_pad_B_matrices(std::vector<std::vector<std::vector<std::float16_t>>> &B_matrices, const int num_matrices) {

    for (int i = 0; i < num_matrices; i++){
        B_matrices[i] = mmul_pad_matrix_B(B_matrices[i]);
    }
}


//////////////////////////////////////////////////////
//                                                  //
//      ELEM Preprocessing                          //
//                                                  //
//////////////////////////////////////////////////////


void flip_matrix_vertical(std::vector<std::vector<std::float16_t>>& m) {
    int rows = m.size();

    for (int i = 0; i < rows / 2; i++) {
        std::swap(m[i], m[rows - 1 - i]);
    }
}

void flip_matrices_vertical(std::vector<std::vector<std::vector<std::float16_t>>>& matrices, const int num_matrices) {
    for (int i = 0; i < num_matrices; i++){
        flip_matrix_vertical(matrices[i]);
    }
}


//////////////////////////////////////////////////////
//                                                  //
//      Matrix Stuff                                //
//                                                  //
//////////////////////////////////////////////////////

void fill_empty_lines(std::ofstream &out_file, const int &mem_size, const int &curr_entry_count, const bool &for_scan_chain){

    int blank_lines = mem_size - curr_entry_count;

    for (size_t i = 0; i < blank_lines; i++){
        out_file << print_zeroes(8);
        if (for_scan_chain){
            out_file << "\n";
        }
        out_file << print_zeroes(8);
    }
}

void write_matrix_to_file(std::ofstream &out_file, std::vector<std::vector<std::float16_t>>& matrix, int curr_entry_count, const bool for_scan_chain){

    int num_rows = matrix.size();
    int num_cols = matrix[0].size();

    for (size_t row = 0; row < num_rows; ++row) {
            
        for (size_t col = 0; col < num_cols; ++col) {

            uint16_t bits = std::bit_cast<uint16_t>(matrix[row][col]);
            out_file << std::hex << std::setw(4) << std::setfill('0') << bits;

            if(for_scan_chain && col%2){
                out_file << "\n";
            }
            
        }
        curr_entry_count += 1;
        
        if(!for_scan_chain){
            out_file << "\n";
        }
    }
}

void write_matrices_to_file(const std::string& filename, std::vector<std::vector<std::vector<std::float16_t>>>& matrices, const int num_matrices, const int mem_size, bool for_scan_chain = false) {
    
    std::ofstream out_file(filename);

    if (!out_file) {
        std::cerr << "Couldn't open " << filename << std::endl;
        exit(1);
    }
    
    int curr_entry_count    = 0;

    for (size_t matrix_index = 0; matrix_index < num_matrices; matrix_index++) {
            write_matrix_to_file(out_file, matrices[matrix_index], curr_entry_count, for_scan_chain);         
    }

    fill_empty_lines(out_file, mem_size, curr_entry_count, for_scan_chain);

    out_file.close();
}


//////////////////////////////////////////////////////
//                                                  //
//      Sequential Stuff                            //
//                                                  //
//////////////////////////////////////////////////////


void write_seqb_to_file_hex(const std::string &filename, const bool for_scan_chain){
    
    std::ofstream out_file(filename);

    if (!out_file){
        std::cerr << "Couldn't open " << filename << std::endl;
        exit(1);
    }

    out_file << print_zeroes(4) << print_zeroes(4);
    if (for_scan_chain){
        out_file << "\n";
    }
    out_file << print_zeroes(4) << print_zeroes(4) << "\n";



    for (int i = 0; i < 171 ; i++){
        out_file << "c000";
        out_file << print_zeroes(4);
        if (for_scan_chain){
            out_file << "\n";
        } 
        out_file << print_zeroes(4) << print_zeroes(4) << "\n"; // col 2 in memory goes to col 2 in PE Array
    }
    for (int i = 0; i < 171; i++){
        out_file << print_zeroes(4) << print_zeroes(4);
        if (for_scan_chain){
            out_file << "\n";
        }
        out_file << print_zeroes(4) << print_zeroes(4) << "\n";
    }

    out_file << "c000" << print_zeroes(4);
    if (for_scan_chain){
        out_file << "\n";
    }
    out_file << print_zeroes(4) << print_zeroes(4) << "\n";
}

void write_seqa_to_file_hex(const std::string &filename, const bool for_scan_chain){

    std::ofstream out_file(filename);

    if (!out_file){
        std::cerr << "Couldn't open " << filename << std::endl;
    }

    uint16_t bits = std::bit_cast<uint16_t>(f16(50));

    for (int i = 0; i < 344; i++){ 
        out_file << print_zeroes(4) << print_zeroes(4);
        if (for_scan_chain){
            out_file << "\n";
        }
        out_file << std::hex << std::setw(4) << std::setfill('0') << bits;
        out_file << print_zeroes(4) << "\n";
    }

}


//////////////////////////////////////////////////////
//                                                  //
//      SRAM C Stuff                                //
//                                                  //
//////////////////////////////////////////////////////

void initialize_c(const bool for_scan_chain, const int mem_size){

    std::ofstream out_file("sram_c.hex");

    if (!out_file) {
        std::cerr << "Couldn't open sram_c" << std::endl;
        exit(1);
    }


    for(int i = 0;  i < mem_size; i++){
        out_file << print_zeroes(4) << print_zeroes(4);
        if(for_scan_chain){
            out_file << "\n";
        }
        out_file << print_zeroes(4) << print_zeroes(4);
        out_file << "\n";

    }

}



#endif



