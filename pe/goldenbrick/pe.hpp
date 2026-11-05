#ifndef PE_GOLDEN_BRICK_HPP
#define PE_GOLDEN_BRICK_HPP

#include <iostream>
#include <array>
#include <cstdint>
#include <stdfloat>

enum OP {
    IMMEDIATE,  // 3'b000
    ADD,        // 3'b001
    SUB,        // 3'b010
    MUL,        // 3'b011
    MAC,        // 3'b100
    LSR,        // 3'b101
    XOR,        // 3'b110
    MAX         // 3'b111
};

enum DIRECTION {
    NORTH,
    EAST,
    SOUTH,
    WEST,
};

std::random_device rd;
std::mt19937 gen(rd());

DIRECTION random_direction() {
    std::uniform_int_distribution<int> dist(0, WEST); 
    return static_cast<DIRECTION>(dist(gen));
}

std::float16_t random_float() {
    std::uniform_real_distribution<float> dist(-5.0f, 5.0f);
    return static_cast<std::float16_t>(dist(gen));
}

std::string xs(size_t n) {
    return std::string(n, 'x');
}

template <size_t N, typename T>
std::string get_bits(T val) {
    return std::bitset<N>(static_cast<std::make_unsigned_t<T>>(val)).to_string();
}

template <size_t N>
std::string get_bits(std::float16_t val) {
    static_assert(N == 16, "FP16 must be 16 bits");
    uint16_t bits;
    std::memcpy(&bits, &val, sizeof(bits));
    return std::bitset<16>(bits).to_string();
}


inline uint16_t bits_of(std::float16_t x) {
    uint16_t b;
    std::memcpy(&b, &x, sizeof(b));
    return b;
}

inline std::float16_t from_bits(uint16_t b) {
    std::float16_t x;
    std::memcpy(&x, &b, sizeof(b));
    return x;
}


template <typename T>
struct test{

    private:
    T a_in;
    T b_in;
    size_t test_arr_size = 4;
    T test_array [4];

    public:

    T get_a_in (){
        return a_in;
    }
    T get_b_in (){
        return b_in;
    }

    T* get_test_array (){
        return test_array;
    }

    size_t get_test_arr_size(){
        return test_arr_size;
    }

    void generate_test(){
        a_in = random_float();
        b_in = random_float();
        for (size_t i = 0; i < test_arr_size; i++){
            test_array[i] = random_float(); 
        }
    }

    void print_test(int start, int clear, int writeback, bool is_scan){
        std::cout   << "clear="             <<  get_bits<1>(clear)
                    << "     writeback="    <<  get_bits<1>(writeback)
                    << "     is_scan="      <<  is_scan
                    << "     start="        <<  get_bits<1>(start)
                    << "     |     "
                    << "a_in="              <<  get_bits<16>(a_in)
                    << "     b_in="         <<  get_bits<16>(b_in)
                    << "     north_in="     <<  get_bits<16>(test_array[0])                
                    << "     east_in="      <<  get_bits<16>(test_array[1])                
                    << "     south_in="     <<  get_bits<16>(test_array[2])
                    << "     west_in="      <<  get_bits<16>(test_array[3]);                

    }


};





template <typename T>
class pe {
public:

    pe() :
    is_configed(false),
    input_packet_type(false),
    overwritten_packet_type(false),
    reserved(0),
    op(IMMEDIATE),
    a_dir(NORTH),
    b_dir(NORTH),
    use_original_values(false),
    use_immediate(false),
    immediate(0),
    prev_accum(0),
    prev_result(0),
    selected_a(0),
    selected_b(0)
    {}

    void scan_in_packet (bool input_packet_type_in, bool overwritten_packet_type_in, int reserved_in, OP op_in, 
                    DIRECTION a_dir_in, DIRECTION b_dir_in, bool use_original_values_in,bool use_immediate_in,
                    T immediate_in,T prev_accum_in, T prev_result_in,T selected_a_in, T selected_b_in){
                    
        is_configed                     =   true;
        input_packet_type               =   input_packet_type_in;
        overwritten_packet_type         =   overwritten_packet_type_in;
        reserved                        =   reserved_in;
        op                              =   op_in;
        a_dir                           =   a_dir_in;
        b_dir                           =   b_dir_in;
        use_original_values             =   use_original_values_in;
        use_immediate                   =   use_immediate_in;
        immediate                       =   immediate_in;
        prev_accum                      =   prev_accum_in;
        prev_result                     =   prev_result_in;
        selected_a                      =   selected_a_in;
        selected_b                      =   selected_b_in;

    }

    void print_outputs(bool writeback){
        // print_result(writeback);
        if (is_configed){
            print_valid_packet_out();
        } else {
            print_invalid_packet_out();
        }
    }


    void print_result(bool writeback){
        if (is_configed){
            std::cout   <<  "result="   << get_bits<16>(calculate_result(writeback)) << "     ";   
        } 
        else {
            std::cout   <<  "result="   << "0000000000000000"              << "     ";
        }
    }

    void update_pe(T* test_array, T a_in, T b_in, bool start, bool clear, bool writeback) {

        if (!start){ // change nothing
            return;
        }

        if (clear){
            reserved    = 0;
            prev_accum  = 0;
            prev_result = 0;
            selected_a  = 0;
            selected_b  = 0;
            // rest stay the same
            return;
        }

        if (writeback){
            reserved    = 0;
            prev_result = test_array[0];
            selected_a  = 0;
            selected_b  = 0;
            return;
        }

        
        overwritten_packet_type     =   0;
        reserved                    =   0;
        // op unchanged
        // a_dir unchanged
        // b_dir unchanged
        // use_immediate unchanged
        // immediate unchanged
        

        prev_result                 =   calculate_result(writeback); // update result w/ old accum
        if (op == MAC){
            prev_accum              =   calculate_result(writeback);
        }

        // THIS MUST COME AFTER UPDATING PREV_ACCUM AND PREV_RESULT
        selected_a                  =   n_selected_a(test_array, a_in);
        selected_b                  =   n_selected_b(test_array, b_in);
    }

    // void update_result(bool writeback){
        
    // }

private:

    T n_selected_a(T* test_array, T a_in){
        return use_original_values      ?   a_in    :   test_array[a_dir];
    }

    T n_selected_b(T* test_array, T b_in){
        return  use_immediate           ?   immediate           :
                use_original_values     ?   b_in                :
                                            test_array[b_dir]   ;
    }

    T calculate_result(bool writeback){
        T result;

        if (writeback) {
            return prev_result;
        }

        result = T(0);

        switch (op) {
            case IMMEDIATE:
                result = use_immediate ? immediate : T(0);
                break;
            case ADD: 
                result = selected_a + selected_b;
                break;
            case SUB:
                result = selected_a - selected_b;
                break;
            case MUL:
                result = selected_a * selected_b;
                break;
            case MAC:
                result = prev_accum + (selected_a * selected_b);
                break;
            case LSR: {
                uint16_t a_bits = bits_of(selected_a);

                // Use bottom 4 bits of b as shift amount
                uint16_t b_bits = bits_of(selected_b);
                uint16_t shift  = b_bits & 0xF;   // b[3:0], range 0–15

                uint16_t shifted = a_bits >> shift;
                result = from_bits(shifted);
                break;
            }
            case XOR:
                result = from_bits(bits_of(selected_a) ^ bits_of(selected_b));
                break;
            case MAX: 
                result = (selected_a >= selected_b) ? selected_a : selected_b;
                break;
            default: 
                std::cout << "Unspecified op\n"; 
                exit(1);
                break;
        }

        return result;

    }

    // void print_result(bool writeback){
    //     if (is_configed){
    //         std::cout   <<  "result="   << get_bits<16>(calculate_result(writeback)) << "     ";   
    //     } else {
    //         std::cout   <<  "result="   << "0000000000000000"              << "     ";
    //     }
    // }

    void print_valid_packet_out(){
        std::cout   << "input_packet_type="                     <<  input_packet_type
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

    void print_invalid_packet_out(){
        std::cout   << "input_packet_type="                     <<  xs(1)
                    << "     overwritten_packet_type="          <<  "0"
                    << "     reserved="                         <<  "00000"
                    << "     op="                               <<  xs(3)
                    << "     a_dir="                            <<  xs(2) 
                    << "     b_dir="                            <<  xs(2) 
                    << "     use_original_values="              <<  xs(1)
                    << "     use_immediate="                    <<  xs(1) 
                    << "     immediate="                        <<  xs(16) 

                    << "     prev_accum="                       <<  xs(16)
                    << "     prev_result="                      <<  "0000000000000000"

                    << "     selected_a="                       <<  xs(16)
                    << "     selected_b="                       <<  xs(16);
    }

    bool is_configed;

    bool input_packet_type;
    bool overwritten_packet_type;
    int reserved;
    OP op;
    DIRECTION a_dir;
    DIRECTION b_dir;
    bool use_original_values;
    bool use_immediate;
    T immediate;

    T prev_accum;
    T prev_result;

    T selected_a;
    T selected_b;
};


#endif



