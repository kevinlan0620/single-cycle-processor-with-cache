module Sign_Extend
(
    data_i1,
    data_i2,
    data_i3,
    data_i4,
    data_i5,
    branch_i,
    jal_i,
    auipc_i,
    mem_write_i,
    data_o
);

input  [11:0] data_i1;
input  [11:0] data_i2;
input  [19:0] data_i3;
input  [19:0] data_i4;
input  [11:0] data_i5;
input         branch_i;
input         jal_i;
input         auipc_i;
input         mem_write_i;
output [31:0] data_o;
reg    [31:0] data_o;

always @(*) begin
    if (branch_i)
        data_o = {{19{data_i2[11]}}, data_i2, 1'b0};
    else if (jal_i)
        data_o = {{11{data_i4[19]}}, data_i4, 1'b0};
    else if (auipc_i)
        data_o = {data_i3, 12'b0};
    else if (mem_write_i)
        data_o = {{20{data_i5[11]}}, data_i5};
    else
        data_o = {{20{data_i1[11]}}, data_i1};

end
endmodule