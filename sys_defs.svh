`ifndef SYS_DEFS_SVH
`define SYS_DEFS_SVH

// N x N PE array

`define N 4

// 16 bit architecture but memory words are N*SIZE
`define SIZE            16
`define MEMORY_SIZE     344 
`define WORD_SIZE       (`N*`SIZE)


`define pe_packet_type          1'b0
`define controller_packet_type  1'b1


// func_type
`define SEQ_FUNC        2'b00
`define MMUL_FUNC       2'b01
`define ELEMENT_FUNC    2'b10
`define BLANK_FUNC      2'b11



`define SEQ_START_STATE             3'b000
`define SEQ_CLEARED_STATE           3'b001
`define SEQ_PRE_READ_STATE          3'b010
`define SEQ_READ_STATE              3'b011
`define SEQ_PRE_WRITE_STATE         3'b100
`define SEQ_READ_AND_WRITE_STATE    3'b101
`define SEQ_WRITE_STATE             3'b110
`define SEQ_DONE_STATE              3'b111




`define ELEM_START_STATE             3'b000
`define ELEM_CLEARED_STATE           3'b001
`define ELEM_PRE_READ_STATE          3'b010
`define ELEM_READ_STATE              3'b011
`define ELEM_EVALUATE_STATE          3'b100
`define ELEM_PRE_WRITE_STATE         3'b101
`define ELEM_WRITE_STATE             3'b110
`define ELEM_DONE_STATE              3'b111

`define MMUL_START_STATE            3'b000
`define MMUL_CLEARED_STATE          3'b001
`define MMUL_PRE_READ_STATE         3'b010
`define MMUL_READ_STATE             3'b011
`define MMUL_EVALUATE_STATE         3'b100
`define MMUL_PRE_WRITE_STATE        3'b101
`define MMUL_WRITE_STATE            3'b110
`define MMUL_DONE_STATE             3'b111




// Rounding protocol
// For rounding choices see /usr/caen/synopsys-synth-2023.12-SP5/dw/doc/datasheets/fp_overview2.pdf
// 3'b000 => Round to the nearest FP number
`define ROUNDING_PROTOCOL 3'b000     


typedef logic signed [`SIZE-1:0] DATA;
typedef logic [$clog2(`MEMORY_SIZE)-1:0] MEMORY_ADDRESS;
typedef logic [$clog2(`N*(`N-1))-1:0] TIME; //3N-1 for matrix mul or N^2-N for sequentials
typedef logic [2:0] STATE;



typedef enum logic [2:0] {
    IMMEDIATE   =   3'b000,
    ADD         =   3'b001,
    SUB         =   3'b010,
    MUL         =   3'b011, 
    MAC         =   3'b100,
    LSR         =   3'b101,
    XOR         =   3'b110,
    MAX         =   3'b111
} OP;

typedef enum logic [1:0] {
    NORTH       =   2'b00,
    EAST        =   2'b01,
    SOUTH       =   2'b10,
    WEST        =   2'b11
} DIRECTION;



typedef union packed { // This is 96 bits

    logic [95:0] data_chain_packet;

    struct packed {
        logic                       input_packet_type;              //  [96]
        logic                       overwritten_packet_type;        //  [95]
        logic [4:0]                 reserved;                       //  [94:89]
        OP                          op;                             //  [88:86]
        DIRECTION                   a_dir;                          //  [85:84]
        DIRECTION                   b_dir;                          //  [83:82]
        logic                       use_original_values;            //  [81]]
        logic                       use_immediate;                  //  [80]
        logic signed [`SIZE-1:0]    immediate;                      //  [79:64]
        
        
        logic signed [`SIZE-1:0]    prev_accum;                     //  [63:48]
        logic signed [`SIZE-1:0]    prev_result;                    //  [47:32]
        
        logic signed [`SIZE-1:0]    selected_a;                     //  [31:16] 
        logic signed [`SIZE-1:0]    selected_b;                     //  [15:0]

    } PE_PACKET;


    struct packed {
        logic                       input_packet_type;                                          //  [95]
        logic                       overwritten_packet_type;                                    //  [94]
        logic                       done;                                                       //  [93]
        logic                       reset_asserted;                                             //  [92]
        logic [1:0]                 func_type;                                                  //  [91:90]                         
        logic [2:0]                 state;                                                      //  [89:87]
        TIME                        target;                                                     //  [86:83]   
        TIME                        seq_write_only_target;                                      //  [82:79]
        TIME                        count; // How many cycles to wait until transition          //  [78:75]
        logic                       is_writeback;                                               //  [74]
        logic [9:0]                 reserved1;                                                  //  [73:64]

        logic                       memory_write;                                               //  [63]
        MEMORY_ADDRESS              write_address;                                              //  [62:54]
        logic                       memory_read;                                                //  [53]
        MEMORY_ADDRESS              read_address;                                               //  [52:44]
        logic                       pe_read;                                                    //  [43]
        
        logic [42:0]                reserved2;                                                   // [42:0]
    } CONTROLLER_PACKET;

} DATA_CHAIN_PACKET;




`endif

//var.packet.PE_PACKET.op




