`timescale 1ns/1ps

module XOR2_X1 (
    input A,
    input B,
    output Z
);
    assign Z = A ^ B;
endmodule

module AND2_X1 (
    input A1,
    input A2,
    output ZN
);
    assign ZN = A1 & A2;
endmodule
