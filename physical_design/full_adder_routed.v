// IC Compiler II Version X-2025.06-SP2 Verilog Writer
// Generated on 12/10/2026 at 3:44:38
// Library Name: full_adder_lib
// Block Name: full_adder
// User Label: 
// Write Command: write_verilog /home/stic25/Synopsys/projects/akshitha/3_physical_design/pnr_report/full_adder_routed.v
module full_adder ( a , b , c , sum , carry ) ;
input  a ;
input  b ;
input  c ;
output sum ;
output carry ;

XOR2_X1 U3 ( .A ( c ) , .B ( n2 ) , .Z ( sum ) ) ;
XOR2_X1 U4 ( .A ( a ) , .B ( b ) , .Z ( n2 ) ) ;
INV_X1 U5 ( .A ( n3 ) , .ZN ( carry ) ) ;
AOI22_X1 U6 ( .A1 ( b ) , .A2 ( a ) , .B1 ( n2 ) , .B2 ( c ) , .ZN ( n3 ) ) ;
endmodule


