`timescale 1ps/1ps

module delay_cell1(din, dout);
    input din;
    output reg dout;


    wire [6:0] sig;

   

    CKBD4 CKBD4_inst0(.I(din),.Z(sig[0]));
    CKBD4 CKBD4_inst1(.I(sig[0]),.Z(sig[1]));
    CKBD4 CKBD4_inst2(.I(sig[1]),.Z(sig[2]));
    CKBD4 CKBD4_inst3(.I(sig[2]),.Z(sig[3]));
    CKBD4 CKBD4_inst4(.I(sig[3]),.Z(sig[4]));
    CKBD4 CKBD4_inst5(.I(sig[4]),.Z(sig[5]));
    CKBD4 CKBD4_inst6(.I(sig[5]),.Z(sig[6]));
    CKBD4 CKBD4_inst7(.I(sig[6]),.Z(dout));

endmodule



