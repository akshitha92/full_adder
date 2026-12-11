`timescale 1ns/1ps
module gls_tb;

reg a,b;
wire sum,carry;

half_adder uut (
    .a(a),
    .b(b),
    .sum(sum),
    .carry(carry)
);

initial
begin
    $dumpfile("gls.vcd");
    $dumpvars(0,gls_tb);

    a=0; b=0; #10;
    a=0; b=1; #10;
    a=1; b=0; #10;
    a=1; b=1; #10;

    $finish;
end

initial
begin
    $monitor("A=%b B=%b SUM=%b CARRY=%b",
              a,b,sum,carry);
end

endmodule
