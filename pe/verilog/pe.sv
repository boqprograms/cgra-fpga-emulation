`include "sys_defs.svh"


// clear should only clear out the accumulated value and the result. Nothing else.

module pe
    (
        input logic clk, clear, writeback, is_scan, start,

        // Configuration Data and scan chain data
        input DATA_CHAIN_PACKET packet_in,

        // Datapath
        input DATA a_in, b_in, 
        input DATA north_in, east_in, south_in, west_in,

        // Outputs
        output DATA result,
        output DATA_CHAIN_PACKET packet_out // Packet result only goes one direction (scan chain direction)
);

    logic add_or_sub_func; // Tells fp addSub unit if doing add (0) or sub (1)
    DATA n_selected_a, n_selected_b;
    DATA add_sub_unit_result, mac_result, mult_result;
    DATA accum;
    DATA_CHAIN_PACKET held_packet;

    // Outputs

    assign packet_out   =   held_packet;

    // parameter Sig width = Word length of fraction field of floating-point numbers a, b, and z
    // parameter exp width = Word length of biased exponent of floating-point numbers a, b, and z
    // sig_width = 10 and exp_width = 5 for 16 bit fp
    // parameter default ieee_compliance = 0 => No support for NaNs and denormals; NaNs are considered infinities and denormals are considered zeros


    DW_fp_addsub #(
                .ieee_compliance(3),
                .sig_width(10), 
                .exp_width(5) 
                ) 
                addSubUnit (
                    .a(held_packet.PE_PACKET.selected_a),
                    .b(held_packet.PE_PACKET.selected_b), 
                    .rnd(`ROUNDING_PROTOCOL),
                    .op(add_or_sub_func),
                    .z(add_sub_unit_result), 
                    .status() //Ignore flags
                );


    // (a * b) + c
    DW_fp_mac #(    // Calls DW_fp_dp2
                .ieee_compliance(1),
                .sig_width(10),
                .exp_width(5)
                )
                macUnit (   
                    .a(held_packet.PE_PACKET.selected_a),
                    .b(held_packet.PE_PACKET.selected_b), 
                    .c(held_packet.PE_PACKET.prev_result),
                    .rnd(`ROUNDING_PROTOCOL),
                    .z(mac_result), 
                    .status() //Ignore flags
                );

    // parameter en_ubr_flag Controls when the underflow before rounding (UBR) flag in status[6] is enabled
    // default en_ubr_flag = 0 => The UBR status flag is disabled (the flag is always 0)
    DW_fp_mult #(
                .ieee_compliance(3),
                .sig_width(10), 
                .exp_width(5) 
                )
                multUnit (
                    .a(held_packet.PE_PACKET.selected_a),
                    .b(held_packet.PE_PACKET.selected_b), 
                    .rnd(`ROUNDING_PROTOCOL),
                    .z(mult_result), 
                    .status() // Ignore flags
                );



    // Input Selection
    always_comb begin

        // Select a value
        n_selected_a = a_in;
        if (!held_packet.PE_PACKET.use_original_values) begin
            case (held_packet.PE_PACKET.a_dir)
                NORTH:
                    n_selected_a = north_in;
                EAST:
                    n_selected_a = east_in;
                SOUTH: 
                    n_selected_a = south_in;
                WEST:
                    n_selected_a = west_in;
                default:
                    n_selected_a = `SIZE'd0;
            endcase
        end

        // Select b value
        n_selected_b = b_in;
        if (held_packet.PE_PACKET.use_immediate) begin
            n_selected_b = held_packet.PE_PACKET.immediate;
        end else if (!held_packet.PE_PACKET.use_original_values) begin
            case (held_packet.PE_PACKET.b_dir)
                NORTH:
                    n_selected_b = north_in;
                EAST:
                    n_selected_b = east_in;
                SOUTH:
                    n_selected_b = south_in;
                WEST:
                    n_selected_b = west_in;
                default:
                    n_selected_b = `SIZE'd0;
            endcase
        end

    end
    // ALU Operations
    always_comb begin

        add_or_sub_func = 1'b0;
        result          = `SIZE'd0;
        accum           = held_packet.PE_PACKET.prev_accum;

        // if (readMode) begin
        // end else begin

        // end
        case (held_packet.PE_PACKET.op)
            IMMEDIATE: begin   
                result = (held_packet.PE_PACKET.use_immediate) ? held_packet.PE_PACKET.immediate : `SIZE'd0; 
            end
            ADD:
                result = add_sub_unit_result; 
            SUB: begin
                add_or_sub_func = 1'b1;
                result = add_sub_unit_result;
            end
            MUL:
                result = mult_result; 
            MAC: begin
                accum = mac_result;
                result = accum;
            end
            LSR:
                result = held_packet.PE_PACKET.selected_a >> held_packet.PE_PACKET.selected_b[3:0];
            XOR:
                result = (held_packet.PE_PACKET.selected_a ^ held_packet.PE_PACKET.selected_b);
            MAX: begin // If equal, return A
                if (held_packet.PE_PACKET.selected_a[15] && ~held_packet.PE_PACKET.selected_b[15]) // A is negative and B is positive
                    result = held_packet.PE_PACKET.selected_b; 
                else if (~held_packet.PE_PACKET.selected_a[15] && held_packet.PE_PACKET.selected_b[15]) // A is positive and B is negative
                    result = held_packet.PE_PACKET.selected_a;
                else if (~held_packet.PE_PACKET.selected_a[15]) begin // A and B are both positive
                    if(held_packet.PE_PACKET.selected_a[14:10] > held_packet.PE_PACKET.selected_b[14:10])
                        result = held_packet.PE_PACKET.selected_a;
                    else if (held_packet.PE_PACKET.selected_a[14:10] < held_packet.PE_PACKET.selected_b[14:10]) 
                        result = held_packet.PE_PACKET.selected_b;
                    else begin
                        if (held_packet.PE_PACKET.selected_a[9:0] < held_packet.PE_PACKET.selected_b[9:0])
                            result = held_packet.PE_PACKET.selected_b;
                        else 
                            result = held_packet.PE_PACKET.selected_a;
                    end
                end else begin // A and B are both negative
                    if (held_packet.PE_PACKET.selected_a[14:10] > held_packet.PE_PACKET.selected_b[14:10])
                        result = held_packet.PE_PACKET.selected_b;
                    else if (held_packet.PE_PACKET.selected_a[14:10] < held_packet.PE_PACKET.selected_b[14:10])
                        result = held_packet.PE_PACKET.selected_a;
                    else begin
                        if (held_packet.PE_PACKET.selected_a[9:0] > held_packet.PE_PACKET.selected_b[9:0])
                            result = held_packet.PE_PACKET.selected_b;
                        else 
                            result = held_packet.PE_PACKET.selected_a;
                    end
                end
            end
            default:
                result = `SIZE'd0;
        endcase


        if (writeback) begin
            result  =    held_packet.PE_PACKET.prev_result;
        end


    end

    // Next Packet
    always_ff @(posedge clk) begin

        if (is_scan) begin

            held_packet     <=  packet_in;

        end else if  (~start) begin

            held_packet     <=  held_packet;

        end else if (clear) begin // Dont change config but clear accumulated value

            held_packet.PE_PACKET.input_packet_type         <=  held_packet.PE_PACKET.input_packet_type;
            held_packet.PE_PACKET.overwritten_packet_type   <=  held_packet.PE_PACKET.overwritten_packet_type;
            held_packet.PE_PACKET.reserved                  <=  '0;
            held_packet.PE_PACKET.op                        <=  held_packet.PE_PACKET.op;
            held_packet.PE_PACKET.a_dir                     <=  held_packet.PE_PACKET.a_dir;
            held_packet.PE_PACKET.b_dir                     <=  held_packet.PE_PACKET.b_dir;
            held_packet.PE_PACKET.use_original_values       <=  held_packet.PE_PACKET.use_original_values;
            held_packet.PE_PACKET.use_immediate             <=  held_packet.PE_PACKET.use_immediate;
            held_packet.PE_PACKET.immediate                 <=  held_packet.PE_PACKET.immediate;
            
            held_packet.PE_PACKET.prev_accum                <=  `SIZE'd0; // Reset accumulated value
            held_packet.PE_PACKET.prev_result               <=  `SIZE'd0; // Reset result value
            
            held_packet.PE_PACKET.selected_a                <=  `SIZE'd0;
            held_packet.PE_PACKET.selected_b                <=  `SIZE'd0;

        end else if (writeback) begin // IGNORES CALCULATED RESULT

            held_packet.PE_PACKET.input_packet_type         <=  held_packet.PE_PACKET.input_packet_type;
            held_packet.PE_PACKET.overwritten_packet_type   <=  held_packet.PE_PACKET.overwritten_packet_type;
            held_packet.PE_PACKET.reserved                  <=  '0;
            held_packet.PE_PACKET.op                        <=  held_packet.PE_PACKET.op;
            held_packet.PE_PACKET.a_dir                     <=  held_packet.PE_PACKET.a_dir;
            held_packet.PE_PACKET.b_dir                     <=  held_packet.PE_PACKET.b_dir;
            held_packet.PE_PACKET.use_original_values       <=  held_packet.PE_PACKET.use_original_values;
            held_packet.PE_PACKET.use_immediate             <=  held_packet.PE_PACKET.use_immediate;
            held_packet.PE_PACKET.immediate                 <=  held_packet.PE_PACKET.immediate;

            held_packet.PE_PACKET.prev_accum                <=  held_packet.PE_PACKET.prev_accum;
            held_packet.PE_PACKET.prev_result               <=  north_in; // Result becomes north result value

            held_packet.PE_PACKET.selected_a                <= `SIZE'd0; // a_in
            held_packet.PE_PACKET.selected_b                <= `SIZE'd0; // a_in


        end else begin

            held_packet.PE_PACKET.input_packet_type         <=  held_packet.PE_PACKET.input_packet_type;
            held_packet.PE_PACKET.overwritten_packet_type   <=  `pe_packet_type;
            held_packet.PE_PACKET.reserved                  <=  '0;
            held_packet.PE_PACKET.op                        <=  held_packet.PE_PACKET.op;
            held_packet.PE_PACKET.a_dir                     <=  held_packet.PE_PACKET.a_dir;
            held_packet.PE_PACKET.b_dir                     <=  held_packet.PE_PACKET.b_dir;
            held_packet.PE_PACKET.use_original_values       <=  held_packet.PE_PACKET.use_original_values;
            held_packet.PE_PACKET.use_immediate             <=  held_packet.PE_PACKET.use_immediate;
            held_packet.PE_PACKET.immediate                 <=  held_packet.PE_PACKET.immediate;

            held_packet.PE_PACKET.prev_result               <=  result; // next PE calculated result
            held_packet.PE_PACKET.prev_accum                <=  accum; // next PE calculated accumulated value

            held_packet.PE_PACKET.selected_a                <=  n_selected_a;
            held_packet.PE_PACKET.selected_b                <=  n_selected_b;

        end
    end


endmodule