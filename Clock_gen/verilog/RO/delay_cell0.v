`timescale 1ps/1ps

module delay_cell0(din, dout);
    input din;
    output reg dout;

    wire [12:0] sig;
    CKBD4 CKBD4_inst0(.I(din),.Z(sig[0]));
    CKBD4 CKBD4_inst1(.I(sig[0]),.Z(sig[1]));
    CKBD4 CKBD4_inst2(.I(sig[1]),.Z(sig[2]));
    CKBD4 CKBD4_inst3(.I(sig[2]),.Z(sig[3]));
    CKBD4 CKBD4_inst4(.I(sig[3]),.Z(sig[4]));
    CKBD4 CKBD4_inst5(.I(sig[4]),.Z(sig[5]));
    CKBD4 CKBD4_inst6(.I(sig[5]),.Z(sig[6]));
    CKBD4 CKBD4_inst7(.I(sig[6]),.Z(sig[7]));
    CKBD4 CKBD4_inst8(.I(sig[7]),.Z(sig[8]));
    CKBD4 CKBD4_inst9(.I(sig[8]),.Z(sig[9]));
    CKBD4 CKBD4_inst10(.I(sig[9]),.Z(sig[10]));
    CKBD4 CKBD4_inst11(.I(sig[10]),.Z(sig[11]));
    CKBD4 CKBD4_inst12(.I(sig[11]),.Z(sig[12]));
    CKBD4 CKBD4_inst13(.I(sig[12]),.Z(dout));


endmodule



