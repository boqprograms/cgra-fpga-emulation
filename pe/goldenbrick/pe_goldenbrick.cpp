#include <iostream>
#include <bitset>
#include <array>
#include <random>
#include <cstdint>
#include <cstring>
#include <stdfloat>
#include "pe.hpp"




template <typename T>
void generate_packet_in( bool& input_packet_type, bool& overwritten_packet_type, int& reserved, DIRECTION& a_dir,
                        DIRECTION& b_dir, T& immediate, T& prev_accum, T& prev_result, T& selected_a, T& selected_b) {
        
    input_packet_type                               =   0;
    overwritten_packet_type                         =   1;
    reserved                                        =   0;
    // op is determined by the loop
    a_dir                                           =   random_direction();
    b_dir                                           =   random_direction();
    // use_immediate is determined by the loop

    prev_result                                     =   0;
    prev_accum                                      =   0;
    
    selected_a                                      =   random_float();
    selected_b                                      =   random_float();
}

template <typename T>
void print_packet_in(bool input_packet_type, bool overwritten_packet_type, int reserved, OP op, DIRECTION a_dir, DIRECTION b_dir, 
                    bool use_original_values, bool use_immediate, T immediate, T prev_accum, T prev_result, T selected_a, T selected_b) {
    std::cout   << "PACKET_IN:     "
                << "input_packet_type="                     <<  input_packet_type
                << "     overwritten_packet_type="          <<  overwritten_packet_type 
                << "     reserved="                         <<  get_bits<5, int>(reserved)
                << "     op="                               <<  get_bits<3, int16_t>(op)
                << "     a_dir="                            <<  get_bits<2>(a_dir) 
                << "     b_dir="                            <<  get_bits<2>(b_dir) 
                << "     use_original_values="              <<  use_original_values
                << "     use_immediate="                    <<  use_immediate 
                << "     immediate="                        <<  get_bits<16>(immediate) 

                << "     prev_accum="                       <<  get_bits<16>(prev_accum)
                << "     prev_result="                      <<  get_bits<16>(prev_result)

                << "     selected_a="                       <<  get_bits<16>(selected_a)
                << "     selected_b="                       <<  get_bits<16>(selected_b);
}



template <typename T>
void run_test_suite(pe<T> &pe, test<T> &test, bool start, bool clear, bool writeback, bool use_original_values, bool use_immediate, int num_trials, OP op, bool &is_first_op){


    bool is_scan = true;

    std::cout << "\nCONFIG PACKET:\n";


    
    test.generate_test();

    test.print_test(start, clear, writeback, is_scan); 

    std::cout << "     |     ";
    
    is_scan = false;
    
    
    //pe.update_comb_result(start, clear, writeback);


    bool            input_packet_type;
    bool            overwritten_packet_type;
    int             reserved;
    DIRECTION       a_dir;
    DIRECTION       b_dir;
    std::float16_t  immediate;
    std::float16_t  prev_result;
    std::float16_t  prev_accum;
    std::float16_t  selected_a;
    std::float16_t  selected_b;


    // Generate packet_in
    generate_packet_in(input_packet_type, overwritten_packet_type, reserved, a_dir, b_dir, immediate,
                        prev_accum, prev_result, selected_a, selected_b);

    print_packet_in(input_packet_type, overwritten_packet_type, reserved, op, a_dir, b_dir, 
                    use_original_values, use_immediate, immediate, prev_accum, prev_result, selected_a, selected_b);

    std::cout << "     |     ";

    pe.print_result(writeback);
    pe.print_outputs(writeback); // wrong


    
    pe.scan_in_packet(input_packet_type, overwritten_packet_type, reserved, op, a_dir, b_dir, use_original_values, 
        use_immediate, immediate, prev_accum, prev_result, selected_a, selected_b); 
        
    
    std::cout << "\n";




    
    for (size_t trial = 0; trial < num_trials; trial++) {


        test.generate_test();
        test.print_test(start, clear, writeback, is_scan);
        std::cout << "     |     ";
        

        print_packet_in(input_packet_type, overwritten_packet_type, reserved, op, a_dir, b_dir, 
                    use_original_values, use_immediate, immediate, prev_accum, prev_result, selected_a, selected_b);
        std::cout << "     |     ";


        pe.print_result(writeback);
        pe.print_outputs(writeback);

        pe.update_pe(test.get_test_array(), test.get_a_in(), test.get_b_in(), start, clear, writeback); // not scanning data
        
        
        std::cout << "\n";



        is_first_op = false;

    }
}

void print_start_cycle(){
    std::cout   <<  "clear=x"
                <<  "     writeback=x"
                <<  "     is_scan=x"
                <<  "     start=x"
                <<  "     |     "
                <<  "a_in=xxxxxxxxxxxxxxxx"
                <<  "     b_in=xxxxxxxxxxxxxxxx"
                <<  "     north_in=xxxxxxxxxxxxxxxx"
                <<  "     east_in=xxxxxxxxxxxxxxxx"
                <<  "     south_in=xxxxxxxxxxxxxxxx"
                <<  "     west_in=xxxxxxxxxxxxxxxx"
                <<  "     |     "
                <<  "PACKET_IN:"
                <<  "     input_packet_type=x"
                <<  "     overwritten_packet_type=x"
                <<  "     reserved=xxxxx"
                <<  "     op=xxx"
                <<  "     a_dir=xx"
                <<  "     b_dir=xx"
                <<  "     use_original_values=x"
                <<  "     use_immediate=x"
                <<  "     immediate=xxxxxxxxxxxxxxxx"
                <<  "     prev_accum=xxxxxxxxxxxxxxxx"
                <<  "     prev_result=xxxxxxxxxxxxxxxx"
                <<  "     selected_a=xxxxxxxxxxxxxxxx" 
                <<  "     selected_b=xxxxxxxxxxxxxxxx"
                <<  "     |     "
                <<  "result=0000000000000000" // this is okay since this is the default comb value
                <<  "     input_packet_type=x"
                <<  "     overwritten_packet_type=x"
                <<  "     reserved=xxxxx"
                <<  "     op=xxx"
                <<  "     a_dir=xx"
                <<  "     b_dir=xx"
                <<  "     use_original_values=x"
                <<  "     use_immediate=x"
                <<  "     immediate=xxxxxxxxxxxxxxxx"
                <<  "     prev_accum=xxxxxxxxxxxxxxxx"
                <<  "     prev_result=xxxxxxxxxxxxxxxx"
                <<  "     selected_a=xxxxxxxxxxxxxxxx"
                <<  "     selected_b=xxxxxxxxxxxxxxxx"
                <<  "\n";
}


int main (int argc, char *argv[]){

    size_t num_trials = 1000; // num trials of each PE block config 
    
    bool is_first_op = true;

    print_start_cycle();


    pe<std::float16_t> pe;
    test<std::float16_t> test;


    for (int start = 1; start > -1; start--) {

        for (int clear = 0; clear < 2; clear++){

            for (size_t i = 0; i <= MAX; i++){
                OP op = static_cast<OP>(i);

                for (size_t writeback = 0; writeback < 2; writeback++){
                    
                    for (int use_original_values = 0; use_original_values < 2; use_original_values++){
                        
                        for (int use_immediate = 0; use_immediate < 2; use_immediate++){
                            
                            run_test_suite(pe, test, start, clear, writeback, use_original_values, use_immediate, num_trials, op, is_first_op);

                        }
                    }
                }
            }
        }
    }
}



