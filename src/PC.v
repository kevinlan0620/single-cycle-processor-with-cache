module PC(
    input               i_clk,
    input               i_rst_n,
    input  [31:0]      PC_next_taken,
    input               i_DMEM_stall,
    output reg [31:0]  PC
);

    // -------------------------------------------------------
    // PC part
    // -------------------------------------------------------
    wire [31:0] PC_update;
    assign PC_update = i_DMEM_stall ? PC : PC_next_taken;

    always @(posedge i_clk or negedge i_rst_n) begin
        // $display("%d", i_rst_n);
        // $display("PC Update: %h", PC_update);
        if (!i_rst_n) begin
            PC <= 32'h00010000; // Do not modify this value!!!
        end
        else begin
            PC <= PC_update; 
            // PC <= PC_next_taken;
        end
        // $display("DBG: PC=0x%08h instr=0x%08h RegWrite=%b MemRead=%b MemWrite=%b finish=%b",PC, i_IMEM_data, RegWrite, MemRead, MemWrite, o_finish);
        // $display("PC: %h, Stall: %b, Next: %h", PC, i_DMEM_stall, PC_next_taken);
    end

endmodule