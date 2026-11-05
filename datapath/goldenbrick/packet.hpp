#ifndef PACKET_HPP
#define PACKET_HPP


//////////////////////////////////////////////////////
//                                                  //
//      Global Use                                  //
//                                                  //
//////////////////////////////////////////////////////

enum Op{
    IMMEDIATE,  //3'b000
    ADD,        //3'b001
    SUB,        //3'b010
    MUL,        //3'b011
    MAC,        //3'b100
    LSR,        //3'b101
    XOR,        //3'b110
    MAX         //3'b111
};

enum Direction {
    NORTH,
    EAST,
    SOUTH,
    WEST,
};

enum FUNC_TYPE {
    SEQ_FUNC,
    MMUL_FUNC,
    ELEMENT_FUNC
};

auto f16 = [](float x){ return std::float16_t(x); };

constexpr std::float16_t f16_bits(uint16_t bits) {
    return std::bit_cast<std::float16_t>(bits);
}

template <size_t N>
std::string getBits(std::float16_t val) {
    static_assert(N == 16, "FP16 must be 16 bits");
    uint16_t bits;
    std::memcpy(&bits, &val, sizeof(bits));
    return std::bitset<16>(bits).to_string();
}

template <size_t N, typename T>
std::string getBits(T val){ 
    return std::bitset<N>(static_cast<std::make_unsigned_t<T>>(val)).to_string(); 
}

std::string printZeroes(int n){
    std::string return_string;
    for (int i = 0 ; i < n;  i++){
        return_string.append("0");
    }
    return return_string;
}


#endif



