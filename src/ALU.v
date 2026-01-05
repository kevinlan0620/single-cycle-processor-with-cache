module ALU
(
    src1_i,
    src2_i,
    ALU_control_i,
    result_o,
    zero_o
);

input  [31:0] src1_i;
input  [31:0] src2_i;
input  [3:0]  ALU_control_i; 
output [31:0] result_o;
reg    [31:0] result_o;
output        zero_o;

always @(*) begin
    case (ALU_control_i)
        4'b0000: result_o = $signed(src1_i) + $signed(src2_i); // ADD, ADDI, LW, JALR
        4'b0001: result_o = $signed(src1_i) - $signed(src2_i); // SUB
        4'b0010: result_o = $signed(src1_i) & $signed(src2_i); // AND
        4'b0011: result_o = $signed(src1_i) ^ $signed(src2_i); // XOR
        4'b0100: result_o = $signed(src1_i) << $signed(src2_i[4:0]); // SLLI
        4'b0101: result_o = $signed(src1_i) * $signed(src2_i); // MUL
        4'b0110: result_o = $signed(src1_i) >>> $signed(src2_i[4:0]); // SRAI
        4'b0111: result_o = ($signed(src1_i) < $signed(src2_i)) ? 32'b1 : 32'b0; // SLTI
        4'b1000: result_o = ($signed(src1_i) != $signed(src2_i)) ? 32'b0 : 32'b1; // BNE
        4'b1001: result_o = ($signed(src1_i) >= $signed(src2_i)) ? 32'b0 : 32'b1; // BGE
        4'b1010: result_o = ($signed(src1_i) < $signed(src2_i)) ? 32'b0 : 32'b1; // BLT
        default: result_o = 32'b0;
    endcase
end

assign zero_o = (result_o == 32'b0) ? 1'b1 : 1'b0;

endmodule