module ALU_Control
(
    ALUOp_i,
    funct7_i,
    funct3_i,
    ALUCtrl_o,
);

input  [1:0]  ALUOp_i;
input  [6:0]  funct7_i;
input  [2:0]  funct3_i;
output [3:0]  ALUCtrl_o;
reg    [3:0]  ALUCtrl_o; 

always @(*) begin
    case (ALUOp_i)
        2'b10: begin
            case ({funct7_i, funct3_i})
                10'b0000000_111: ALUCtrl_o = 4'b0010; // AND
                10'b0000000_100: ALUCtrl_o = 4'b0011; // XOR
                10'b0000000_001: ALUCtrl_o = 4'b0100; // SLL
                10'b0000000_000: ALUCtrl_o = 4'b0000; // ADD
                10'b0100000_000: ALUCtrl_o = 4'b0001; // SUB
                10'b0000001_000: ALUCtrl_o = 4'b0101; // MUL
                default:         ALUCtrl_o = 4'b1111; // NOP
            endcase
        end
        2'b11: begin 
            case (funct3_i)
                3'b000: ALUCtrl_o = 4'b0000; // ADDI
                3'b001: ALUCtrl_o = 4'b0100; // SLLI
                3'b010: ALUCtrl_o = 4'b0111; // SLTI
                3'b101: ALUCtrl_o = 4'b0110; // SRAI
                default:ALUCtrl_o = 4'b1111; // NOP
            endcase
        end
        2'b00: begin
                ALUCtrl_o = 4'b0000; // LW/SW/JALR/AUIPC
        end
        2'b01: begin
            case (funct3_i)
                3'b000: ALUCtrl_o = 4'b0001; // BEQ
                3'b001: ALUCtrl_o = 4'b1000; // BNE
                3'b100: ALUCtrl_o = 4'b1010; // BLT
                3'b101: ALUCtrl_o = 4'b1001; // BGE
                default: ALUCtrl_o = 4'b1111; // NOP
            endcase
        end
        // default: ALUCtrl_o = 4'b1111; // NOP
    endcase
end
endmodule