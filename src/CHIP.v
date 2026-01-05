//----------------------------- DO NOT MODIFY THE I/O INTERFACE!! ------------------------------//
module CPU #(                                                                                  //
    parameter BIT_W = 32                                                                        //
)(                                                                                              //
    // clock                                                                                    //
        input               i_clk,                                                              //
        input               i_rst_n,                                                            //
    // i_IMEM_data memory                                                                       //
        input  [BIT_W-1:0]  i_IMEM_data,                                                        //
        output [BIT_W-1:0]  o_IMEM_addr,                                                        //
        output              o_IMEM_cen,                                                         //
    // data memory                                                                              //
        input               i_DMEM_stall,                                                       //
        input  [BIT_W-1:0]  i_DMEM_rdata,                                                       //
        output              o_DMEM_cen,                                                         //
        output              o_DMEM_wen,                                                         //
        output [BIT_W-1:0]  o_DMEM_addr,                                                        //
        output [BIT_W-1:0]  o_DMEM_wdata,                                                       //
    // finnish procedure                                                                        //
        output              o_finish,                                                           //
    // cache                                                                                    //
        input               i_cache_finish,                                                     //
        output reg          o_proc_finish                                                       //
);                                                                                              //
//----------------------------- DO NOT MODIFY THE I/O INTERFACE!! ------------------------------//

    wire [31:0] PC_current;
    wire [31:0] PC_next;
    wire [31:0] RS1_data;
    wire [31:0] RS2_data;
    wire [31:0] ALU_result;
    wire        RegWrite;
    wire        Branch;
    wire        MemRead;
    wire        MemtoReg;
    wire        MemWrite;
    wire [31:0] imm_data;
    wire [31:0] ALU_src2;
    wire [31:0] ALU_src1;
    wire        ALU_src;
    wire [1:0]  ALUOp;
    wire [3:0]  ALU_control;
    wire        zero;
    wire [31:0] Branch_addr;
    wire [31:0] PC_next_taken;
    wire [31:0] wb_data;
    wire [31:0] wb_data_mux;
    wire [31:0] PC_next_mux;
    wire        is_jal;
    wire        is_jalr;
    wire        is_auipc;

    assign o_IMEM_addr = PC_current;
    assign o_IMEM_cen  = 1'b1;         
    assign o_DMEM_addr  = ALU_result;  
    assign o_DMEM_wdata = RS2_data;   
    assign o_DMEM_cen   = MemRead | MemWrite; 
    assign o_DMEM_wen   = MemWrite;

    always @(*) begin
        if (o_finish) begin
            o_proc_finish = 1'b1;
        end else begin
            o_proc_finish = 1'b0;
        end
    end
    
    // -------------------------------------------------------
    // PC part
    // -------------------------------------------------------
    PC u_PC(
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .PC_next_taken(PC_next_taken),
        .i_DMEM_stall(i_DMEM_stall),
        .PC(PC_current)
    );
    
    // ----------------- DEBUG: print PC each cycle -----------------
    // always @(posedge i_clk) begin
    //     if (i_rst_n) begin
    //         $display("[time %0t] PC = %h  instr = %h", $time, PC_current, i_IMEM_data);
    //     end
    // end
// --------------------------------------------------------------

    // You can design the below modules, or define your own modules to complete the CPU design
    // -------------- ABOUT PC ---------------- //

    // PC = PC + 4
    Adder u_Add_PC(
        .src1_i(PC_current),
        .src2_i(32'h00000004),
        .sum_o(PC_next)
    );

    // PC = PC (branch or jal) or reg[rs1] (JALR) + immediate
    MUX32 u_MUX_Branch_Adder(
        .data1_i(PC_current),
        .data2_i(RS1_data),
        .select_i(is_jalr), 
        .data_o(PC_next_mux)
    );

    Adder u_branch_adder(
        .src1_i(PC_next_mux),
        .src2_i(imm_data),
        .sum_o(Branch_addr)
    );

    // PC = PC + 4 or [PC (branch or jal) or reg[rs1] (JALR)] + immediate
    MUX32 u_MUX_PC_Branch(
        .data1_i(PC_next),
        .data2_i(Branch_addr),
        .select_i(is_jal | is_jalr | (Branch & zero)), 
        .data_o(PC_next_taken)
    );

    // -------------- ABOUT INSTRUCTION MEMORY ---------------- //

    

    Control u_Control(
        .opcode_i(i_IMEM_data[6:0]),
        .ALUOp_o(ALUOp),
        .ALU_src_o(ALU_src),
        .RegWrite_o(RegWrite),
        .Branch_o(Branch),
        .MemRead_o(MemRead),
        .MemtoReg_o(MemtoReg),
        .MemWrite_o(MemWrite),
        .is_jalr_o(is_jalr),
        .is_jal_o(is_jal),
        .is_auipc_o(is_auipc),
        .finish_o(o_finish)
    );
    
    // MUX32 u_MUX_RegDst(
    //     .data1_i(i_IMEM_data[24:20]),
    //     .data2_i(i_IMEM_data[11:7]),
    //     .select_i(RegDst), // change this signal to select different PC source
    //     .data_o(WriteReg)
    // );

    // TODO: Reg_file wire connection
    Reg_file reg0(               
        .i_clk  (i_clk),             
        .i_rst_n(i_rst_n), 
        // input        
        .wen    (RegWrite & ~i_DMEM_stall),          
        .rs1    (i_IMEM_data[19:15]),                
        .rs2    (i_IMEM_data[24:20]),                
        .rd     (i_IMEM_data[11:7]),                 
        .wdata  (wb_data_mux),             
        .rdata1 (RS1_data),           
        .rdata2 (RS2_data)
    );

    // always @(posedge i_clk) begin
    //     if (RegWrite & ~i_DMEM_stall) begin
    //         $display("[time %0t] Write Reg[%0d] = %h", $time, i_IMEM_data[11:7], wb_data_mux);
    //     end
    // end

    MUX32 u_MUX_AUIPC(
        .data1_i(RS1_data),
        .data2_i(PC_current),
        .select_i(is_auipc), 
        .data_o(ALU_src1)
    );

    Sign_Extend u_Sign_Extend(
        .data_i1(i_IMEM_data[31:20]),
        .data_i2({i_IMEM_data[31], i_IMEM_data[7], i_IMEM_data[30:25], i_IMEM_data[11:8]}),
        .data_i3({i_IMEM_data[31:12]}),
        .data_i4({i_IMEM_data[31], i_IMEM_data[19:12], i_IMEM_data[20], i_IMEM_data[30:21]}),
        .data_i5({i_IMEM_data[31:25], i_IMEM_data[11:7]}),
        .mem_write_i(MemWrite),
        .branch_i(Branch),
        .jal_i(is_jal),
        .auipc_i(is_auipc),
        .data_o(imm_data)
    );

    MUX32 u_MUX_ALUSrc(
        .data1_i(RS2_data),
        .data2_i(imm_data),
        .select_i(ALU_src),
        .data_o(ALU_src2)
    );

    ALU u_ALU(
        .src1_i(ALU_src1),
        .src2_i(ALU_src2),
        .ALU_control_i(ALU_control),
        .result_o(ALU_result),
        .zero_o(zero)
    );
    
    // -------------- ABOUT DATA MEMORY ---------------- //



    // -------------- ABOUT WRITE BACK ---------------- //

    MUX32 u_MUX_MemtoReg(
        .data1_i(ALU_result),
        .data2_i(i_DMEM_rdata),
        .select_i(MemtoReg),
        .data_o(wb_data)
    );
    
    MUX32 u_MUX_WB(
        .data1_i(wb_data),
        .data2_i(PC_next),
        .select_i(is_jal | is_jalr),
        .data_o(wb_data_mux)
    );
    
    // -------------- ABOUT ALU CONTROL ---------------- //

    ALU_Control u_ALU_Control(
        .ALUOp_i(ALUOp),
        .funct7_i(i_IMEM_data[31:25]),
        .funct3_i(i_IMEM_data[14:12]),
        .ALUCtrl_o(ALU_control)
    );

    // -------------- ABOUT MEMORY & CACHE ---------------- //

endmodule 
