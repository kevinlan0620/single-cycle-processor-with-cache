module Control
(
    opcode_i,
    ALUOp_o,
    ALU_src_o,
    RegWrite_o,
    Branch_o,
    MemRead_o,
    MemtoReg_o,
    MemWrite_o,
    is_jalr_o,
    is_jal_o,
    is_auipc_o,
    finish_o
);

input  [6:0] opcode_i;
output [1:0]  ALUOp_o;  
reg    [1:0]  ALUOp_o;
output       ALU_src_o;  
reg          ALU_src_o;
output       RegWrite_o;   
reg          RegWrite_o;
output       Branch_o;
reg          Branch_o;   
output       MemRead_o;  
reg          MemRead_o; 
output       MemtoReg_o; 
reg          MemtoReg_o;  
output       MemWrite_o; 
reg          MemWrite_o;  
// output       RegDst_o;
// reg          RegDst_o;
output       is_jalr_o;
reg          is_jalr_o;
output       is_jal_o;
reg          is_jal_o;
output       is_auipc_o;
reg          is_auipc_o;
output       finish_o;
reg          finish_o;


always @(*) begin
    case (opcode_i)
        7'b0110011: begin // add, sub, and, xor, mul
            RegWrite_o = 1'b1; 
            ALUOp_o = 2'b10; 
            ALU_src_o = 1'b0;
            Branch_o = 1'b0;
            MemRead_o = 1'b0;
            MemtoReg_o = 1'b0;
            MemWrite_o = 1'b0;
            // RegDst_o = 1'b1;
            is_jalr_o = 1'b0;
            is_jal_o = 1'b0;
            is_auipc_o = 1'b0;
            finish_o = 1'b0;
        end
        7'b0010011: begin // addi, slli, slti, srai
            RegWrite_o = 1'b1;
            ALUOp_o = 2'b11; 
            ALU_src_o = 1'b1;
            Branch_o = 1'b0;
            MemRead_o = 1'b0;
            MemtoReg_o = 1'b0;
            MemWrite_o = 1'b0;
            // RegDst_o = 1'b1;
            is_jalr_o = 1'b0;
            is_jal_o = 1'b0;
            is_auipc_o = 1'b0;
            finish_o = 1'b0;
        end
        7'b0000011: begin  // lw
            RegWrite_o = 1'b1; 
            ALUOp_o = 2'b00; 
            ALU_src_o = 1'b1;
            Branch_o = 1'b0;
            MemRead_o = 1'b1;
            MemtoReg_o = 1'b1;
            MemWrite_o = 1'b0;
            // RegDst_o = 1'b1;
            is_jalr_o = 1'b0;
            is_jal_o = 1'b0;
            is_auipc_o = 1'b0;
            finish_o = 1'b0;
        end
        7'b1100111: begin // jalr
            RegWrite_o = 1'b1; 
            ALUOp_o = 2'b00; 
            ALU_src_o = 1'b1;
            Branch_o = 1'b0;
            MemRead_o = 1'b0;
            MemtoReg_o = 1'b0;
            MemWrite_o = 1'b0;
            // RegDst_o = 1'b1;
            is_jalr_o = 1'b1;
            is_jal_o = 1'b0;
            is_auipc_o = 1'b0;
            finish_o = 1'b0;
        end
        7'b0100011: begin // sw
            RegWrite_o = 1'b0; 
            ALUOp_o = 2'b00; 
            ALU_src_o = 1'b1;
            Branch_o = 1'b0;
            MemRead_o = 1'b0;
            MemtoReg_o = 1'b0;
            MemWrite_o = 1'b1;
            // RegDst_o = 1'b0;
            is_jalr_o = 1'b0;
            is_jal_o = 1'b0;
            is_auipc_o = 1'b0;
            finish_o = 1'b0;
        end
        7'b1100011: begin  // beq, bne, blt, bge
            RegWrite_o = 1'b0; 
            ALUOp_o = 2'b01; 
            ALU_src_o = 1'b0;
            Branch_o = 1'b1;
            MemRead_o = 1'b0;
            MemtoReg_o = 1'b0;
            MemWrite_o = 1'b0;
            // RegDst_o = 1'b0;
            is_jalr_o = 1'b0;
            is_jal_o = 1'b0;
            is_auipc_o = 1'b0;
            finish_o = 1'b0;
        end
        7'b0010111: begin // auipc
            RegWrite_o = 1'b1; 
            ALUOp_o = 2'b00; 
            ALU_src_o = 1'b0;
            Branch_o = 1'b0;
            MemRead_o = 1'b0;
            MemtoReg_o = 1'b0;
            MemWrite_o = 1'b0;
            // RegDst_o = 1'b0;
            is_jalr_o = 1'b0;
            is_jal_o = 1'b0;
            is_auipc_o = 1'b1;
            finish_o = 1'b0;
        end
        7'b1101111: begin // jal
            RegWrite_o = 1'b1; 
            ALUOp_o = 2'b00; 
            ALU_src_o = 1'b0;
            Branch_o = 1'b0;
            MemRead_o = 1'b0;
            MemtoReg_o = 1'b0;
            MemWrite_o = 1'b0;
            // RegDst_o = 1'b0;
            is_jalr_o = 1'b0;
            is_jal_o = 1'b1;
            is_auipc_o = 1'b0;
            finish_o = 1'b0;
        end
        7'b1110011: begin // ecall
            RegWrite_o = 1'b0; 
            ALUOp_o = 2'b00; 
            ALU_src_o = 1'b0;
            Branch_o = 1'b0;
            MemRead_o = 1'b0;
            MemtoReg_o = 1'b0;
            MemWrite_o = 1'b0;  
            // RegDst_o = 1'b0;
            is_jalr_o = 1'b0;
            is_jal_o = 1'b0;
            is_auipc_o = 1'b0;
            finish_o = 1'b1;
        end
        default: begin // NOP
            RegWrite_o = 1'b0; 
            ALUOp_o = 2'b00; 
            ALU_src_o = 1'b0;
            Branch_o = 1'b0;
            MemRead_o = 1'b0;
            MemtoReg_o = 1'b0;
            MemWrite_o = 1'b0;  
            // RegDst_o = 1'b0;
            is_jalr_o = 1'b0;
            is_jal_o = 1'b0;
            is_auipc_o = 1'b0;
            finish_o = 1'b0;
        end
    endcase
end
endmodule