module Adder
(
    src1_i,
    src2_i,
    sum_o
);

input  [31:0] src1_i;
input  [31:0] src2_i;
output [31:0] sum_o;
reg    [31:0] sum_o;

always @(*) begin
    sum_o = src1_i + src2_i;
end
endmodule
