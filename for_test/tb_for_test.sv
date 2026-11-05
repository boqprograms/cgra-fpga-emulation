//`timescale 1ns/1ps
`timescale 1ns/1ps
`define SCAN_DELAY #50
// 4X4 Array
module tb_for_test;

`define SCAN_CHAIN_LENGTH 87

   // universal
    int file;
    int file3;
    logic rst_n;
    logic scan_id;

    logic clk_i;
    logic is_scan_pin;

    // ------------------------------------------------------
    // Scan pad signals
    // ------------------------------------------------------
    logic scan_phi;
    logic scan_phi_bar;
    logic scan_data_in;
    logic scan_data_out;
    logic scan_load_chip;
    logic scan_load_chain;


   initial begin //defined from the makefile depending which type of make is run
   `ifdef POST_SYN_DEF
         $sdf_annotate("../../../cgra/cgra_gen/syn/cgra.syn.sdf", dut.cgra);
    `endif
    `ifdef POST_APR_DEF
          $sdf_annotate("../../../cgra/cgra_gen/apr/cgra.apr.sdf", dut.cgra,,, "MINIMUM"); //the 3 commas in a row ARE necessary
    `endif
   end

   initial scan_phi = 0;
   initial scan_phi_bar = 0;
   initial scan_data_in = 0;
   initial scan_load_chip = 0;
   initial scan_load_chain = 0;
   initial scan_id = 0;

   initial is_scan_pin = 0;

   test_clk_gen c1 (.clk(clk_i), .rst_n(rst_n));


   for_test dut (
        .rst_n(rst_n),
        .clk_i(clk_i),
        .is_scan_pin(is_scan_pin),

        // Pads
        .scan_id(scan_id),
        .scan_phi(scan_phi),
        .scan_phi_bar(scan_phi_bar),
        .scan_data_in(scan_data_in),
        .scan_data_out(scan_data_out),
        .scan_load_chip(scan_load_chip),
        .scan_load_chain(scan_load_chain)
   );


    int read_file;
    logic [31:0] temp_val;
    string file_path;
    logic [8:0] word;
   initial begin
      file = $fopen("scan_data_out.txt", "w");
      file3 = $fopen("scan_read_out.txt", "w");
      $fsdbDumpfile("tb_for_test.fsdb");
      //$fsdbDumpvars(0, tb_test_scan, "+struct");
      $fsdbDumpvars(0, tb_for_test, "+all", "+struct");
      $fsdbDumpvars("+mda");

      
      
      dummy = 1;
      #(1*`CLK_CYCLE)

      
        
        //write some bs
        write_stuff({2'b00, 4'h0, 3'b000, 9'b0, 2'b01}, temp_val); // Writing start bit
        #(`RESET_CYCLE*`CLK_CYCLE);




        file_path = "/afs/umich.edu/group/e/ece598to/w26/group2/for_test/for_test_gen/goldenbrick";

      $display("Writing to Config");
         //============================PEs + Controller
        read_file = $fopen({file_path, "/datapath_goldenbrick.in"}, "r");
        if (read_file == 0) $fatal("Error: Could not open data.hex");
        
        while (!$feof(read_file)) begin
            if ($fscanf(read_file, "%b\n", temp_val)) begin
                write_stuff({2'b00,4'h0, 4'b1010, 10'h000}, temp_val);
                `SCAN_DELAY;
            end
            if ($fscanf(read_file, "%b\n", temp_val)) begin
                write_stuff({2'b00,4'h0, 4'b1001, 10'h000}, temp_val);
                `SCAN_DELAY;
            end
            if ($fscanf(read_file, "%b\n", temp_val)) begin
                write_stuff({2'b00,4'h0, 4'b1000, 10'h000}, temp_val);
                `SCAN_DELAY;
            end
            is_scan_pin = 1;
            #(`CLK_CYCLE)
            is_scan_pin = 0;
            #(`CLK_CYCLE);
        end

        $fclose(read_file);


        //============================SRAM A
        $display("Writing to SRAM A");
        read_file = $fopen({file_path, "/sram_a.hex"}, "r");
        if (read_file == 0) $fatal("Error: Could not open data.hex");
        
        word = 9'b0;
        while (!$feof(read_file)) begin
            if ($fscanf(read_file, "%h\n", temp_val)) begin
                write_stuff({2'b00, 4'h0, 3'b000, word, 2'b01}, temp_val);
                `SCAN_DELAY;
            end
            if ($fscanf(read_file, "%h\n", temp_val)) begin
                write_stuff({2'b00, 4'h0, 3'b000, word, 2'b00}, temp_val);
                `SCAN_DELAY;
            end
            word = word + 1;
        end

        $fclose(read_file);

        $display("Writing to SRAM B");

        //============================SRAM B
        read_file = $fopen({file_path, "/sram_b.hex"}, "r");
        if (read_file == 0) $fatal("Error: Could not open data.hex");
        
        word = 9'b0;
        while (!$feof(read_file)) begin
            if ($fscanf(read_file, "%h\n", temp_val)) begin
                write_stuff({2'b00, 4'h0, 3'b001, word, 2'b01}, temp_val);
                `SCAN_DELAY;
            end
            if ($fscanf(read_file, "%h\n", temp_val)) begin
                write_stuff({2'b00, 4'h0, 3'b001, word, 2'b00}, temp_val);
                `SCAN_DELAY;
            end
            word = word + 1;
        end

        $fclose(read_file);


      



        $display("Writing to SRAM C");

        //============================SRAM C
        read_file = $fopen({file_path, "/sram_c.hex"}, "r");
        if (read_file == 0) $fatal("Error: Could not open data.hex");
        
        word = 9'b0;
        while (!$feof(read_file)) begin
            if ($fscanf(read_file, "%h\n", temp_val)) begin
                write_stuff({2'b00, 4'h0, 3'b010, word, 2'b01}, temp_val);
                `SCAN_DELAY;
            end
            if ($fscanf(read_file, "%h\n", temp_val)) begin
                write_stuff({2'b00, 4'h0, 3'b010, word, 2'b00}, temp_val);
                `SCAN_DELAY;
            end
            word = word + 1;
        end

        $fclose(read_file);

        





      $display("Writing START");

      write_stuff ({2'b00,4'h0, 4'b1011, 10'h000}, 32'h1); //set start = 1
      #(15*`CLK_CYCLE)


      $display("READING SRAM C");

      for (logic[8:0] i = 0; i < 9'h158; i = i + 1) begin
            read_stuff ({2'b00,4'h0, 2'b10, i[8:0], 2'b01});
            `SCAN_DELAY;
            $fwrite(file3, "%h", static_rdata_read);
            read_stuff ({2'b00,4'h0, 2'b10, i[8:0], 2'b00});
            `SCAN_DELAY;
            $fdisplay(file3, "%h", static_rdata_read);
      end

      #(1*`CLK_CYCLE)
      $finish();
   end

   always begin
      `SCAN_DELAY
      `SCAN_DELAY
      `SCAN_DELAY
      `SCAN_DELAY
      `SCAN_DELAY
      $fwrite(file, "%b", scan_data_out);
      end




   // Scan
  
   //-----------------------------------------
   //  Scan Chain Registers and Tasks
   //-----------------------------------------

   // Scan Registers and Initializations
   


   reg [1-1:0] static_wen;
   reg [1-1:0] static_wen_read;
   initial static_wen      = 1'd0;
   initial static_wen_read = 1'd0;
   reg [1-1:0] static_ren;
   reg [1-1:0] static_ren_read;
   initial static_ren      = 1'd0;
   initial static_ren_read = 1'd0;
   reg [20-1:0] static_addr;
   reg [20-1:0] static_addr_read;
   initial static_addr      = 20'd0;
   initial static_addr_read = 20'd0;
   reg [32-1:0] static_wdata;
   reg [32-1:0] static_wdata_read;
   initial static_wdata      = 32'd0;
   initial static_wdata_read = 32'd0;
   reg [32-1:0] static_rdata;
   reg [32-1:0] static_rdata_read;
   initial static_rdata      = 32'd0;
   initial static_rdata_read = 32'd0;
   reg [1-1:0] static_ready;
   reg [1-1:0] static_ready_read;
   initial static_ready      = 1'd0;
   initial static_ready_read = 1'd0;
   // Scan chain tasks
   
   task load_chip;
      begin
         `SCAN_DELAY scan_load_chip = 1;
         `SCAN_DELAY scan_load_chip = 0;
         `SCAN_DELAY;
         `SCAN_DELAY;
         `SCAN_DELAY;
      end
   endtask

   task load_chain;
      begin
         `SCAN_DELAY scan_load_chain = 1;
         `SCAN_DELAY scan_phi = 1;
         `SCAN_DELAY scan_phi = 0;
         `SCAN_DELAY scan_phi_bar = 1;
         `SCAN_DELAY scan_phi_bar = 0;
         `SCAN_DELAY scan_load_chain = 0;
         `SCAN_DELAY;
         `SCAN_DELAY;
         `SCAN_DELAY;
         `SCAN_DELAY;
      end
   endtask

   task rotate_chain;
      
      integer i;
      
      reg [`SCAN_CHAIN_LENGTH-1:0] data_in;
      reg [`SCAN_CHAIN_LENGTH-1:0] data_out;
      
      begin
         data_in[0:0] = static_wen;
         data_in[1:1] = static_ren;
         data_in[21:2] = static_addr;
         data_in[53:22] = static_wdata;
         data_in[85:54] = static_rdata;
         data_in[86:86] = static_ready;

         for (i = 0; i < `SCAN_CHAIN_LENGTH; i=i+1) begin
            scan_data_in = data_in[0];
            data_out     = {scan_data_out, data_out[`SCAN_CHAIN_LENGTH-1:1]};
            `SCAN_DELAY scan_phi = 1;
            `SCAN_DELAY scan_phi = 0;
            `SCAN_DELAY scan_phi_bar = 1;
            `SCAN_DELAY scan_phi_bar = 0;
            `SCAN_DELAY data_in = data_in >> 1;
         end

         static_wen_read = data_out[0:0];
         static_ren_read = data_out[1:1];
         static_addr_read = data_out[21:2];
         static_wdata_read = data_out[53:22];
         static_rdata_read = data_out[85:54];
         static_ready_read = data_out[86:86];
      end
      
   endtask

   task write_stuff ();
      input [19:0]   addr_in;
      input [31:0]  wdata_in;
      begin
         static_wen = 1;
         static_ren = 0;
         static_addr = addr_in;
         static_wdata = wdata_in;
         static_rdata = 0;
         static_ready = 0;
         rotate_chain();
         load_chip();
         @(negedge clk_i)
         @(negedge clk_i)
         @(negedge clk_i)
         @(negedge clk_i)
         @(negedge clk_i)
         scan_id = ~scan_id;
      end 
   endtask
   
   logic dummy;

   task read_stuff ();
      input [19:0]  addr_in; // modify
      begin
         static_wen = 0;
         static_ren = 1;
         static_addr = addr_in;
         static_wdata = 0;
         static_rdata = 0;
         static_ready = 0;
         rotate_chain();
         load_chip();
         repeat(4) begin
         @(negedge clk_i)
         dummy = 1;
         end
         scan_id = ~scan_id;
         repeat(20) begin
         @(negedge clk_i)
         dummy = 1;
         end
         load_chain();
         rotate_chain();
      end 
   endtask

 

endmodule














