`timescale 1ns/1ps
`include "sys_defs.svh"


module tb_timer();


    integer write_file, read_file;

    logic clk;
    TIME target;
    logic reset, enable, done;



    initial begin
        $fsdbDumpfile("tb_timer.fsdb");
        $fsdbDumpvars(0, DUT, "+all");

        read_file = $fopen("timerGoldenbrick.in", "r");
        if (read_file == 0) begin
            $fatal("Can't open timerGoldenbrick.in");
        end

        write_file = $fopen("tb_timer.txt", "w");
        if (write_file == 0) begin
            $fatal("Can't open tb_timer.txt");
        end

    end


    string line;
    int matched;

    initial begin
        
        
        clk = 1'b0;
        target = '0;
        reset = 1'b1;
        enable = 1'b0;

        @(posedge clk);
        @(posedge clk);
        @(posedge clk);
        #1;
        reset = 1'b0;
        target = 5'd5;
        @(posedge clk);
        @(posedge clk);
        @(posedge clk);
        #1;
        enable = 1'b1;

        // while (!$feof(read_file)) begin
        //     @(negedge clk);

        //     is_scan = 1'b0;

        //     line = "";
        //     void'($fgets(line, read_file));

        //     // Try parsing as config packet first
        //     matched = $sscanf(line,
        //         "op=%b a_dir=%b b_dir=%b immediate=%b use_immediate=%b use_original_values=%b accum=%b result=%b writeback=%b",
        //         packet_in.PE_PACKET.op, packet_in.PE_PACKET.a_dir, packet_in.PE_PACKET.b_dir, packet_in.PE_PACKET.immediate, packet_in.PE_PACKET.use_immediate, packet_in.PE_PACKET.use_original_values, packet_in.PE_PACKET.accum, packet_in.PE_PACKET.result, writeback
        //     );

        //     if (matched == 9) begin
        //         // successfully parsed a config packet line
        //         is_scan <= 1'b1;
                
        //     end else begin
        //         // otherwise, try parsing as data input line
        //         matched = $sscanf(line,
        //             "north_in=%b east_in=%b south_in=%b west_in=%b a_in=%b b_in=%b a_out=%*b b_out=%*b result=%*b",
        //             north_in, east_in, south_in, west_in, a_in, b_in
        //         );
        //     end

            

        // end

        for(int i = 0; i < 20; i++) begin
            // if (done == 1'b1)
            //     target++;
            @(posedge clk);
        end


        $fclose(read_file);
        $fclose(write_file);
        $finish;

    end

    always @(posedge clk) begin
        if (~reset) begin

        $fdisplay(write_file, "target=%d     reset=%b     enable=%b     done=%b", target, reset, enable, done);
        end

    end




    always #10 clk = ~clk;


    timer DUT(
        .clk(clk),
        .target(target), 
        .reset(reset),
        .enable(enable),
        .done(done)
    );


endmodule





