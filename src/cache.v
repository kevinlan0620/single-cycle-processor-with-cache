
module Cache#(
        parameter BIT_W = 32,
        parameter ADDR_W = 32
    )(
        input i_clk,
        input i_rst_n,
        // processor interface
            input i_proc_cen,
            input i_proc_wen,
            input [ADDR_W-1:0] i_proc_addr,
            input [BIT_W-1:0]  i_proc_wdata,
            output reg [BIT_W-1:0] o_proc_rdata,
            output reg o_proc_stall,
            input i_proc_finish,
            output reg o_cache_finish,
        // memory interface
            output reg o_mem_cen,
            output reg o_mem_wen,
            output reg [ADDR_W-1:0] o_mem_addr,
            output reg [BIT_W*4-1:0]  o_mem_wdata,
            input [BIT_W*4-1:0] i_mem_rdata,
            input i_mem_stall,
            output reg o_cache_available,
        // others
        input  [ADDR_W-1: 0] i_offset
    );

    // assign o_cache_available = 0; // change this value to 1 if the cache is implemented
    always @(*) begin
        if (i_proc_finish) begin
            o_cache_finish = 1;
        end else begin
            o_cache_finish = 0;
        end
    end
    
    wire    [ADDR_W-1:0]  addr_true;
    assign addr_true = i_proc_addr - i_offset;
    
    wire [ADDR_W-1:0] addr_save;
    assign addr_save = addr_true;
    wire [BIT_W-1:0]  wdata_save;
    assign wdata_save = i_proc_wdata;

    // //------------------------------------------//
    // //         //  default connection              //
    // assign o_mem_cen = i_proc_cen;              //
    // assign o_mem_wen = i_proc_wen;              //
    // assign o_mem_addr = i_proc_addr;            //
    // assign o_mem_wdata = i_proc_wdata;          //
    // assign o_proc_rdata = i_mem_rdata[0+:BIT_W];//
    // assign o_proc_stall = i_mem_stall;          //
    // // //------------------------------------------//

    // // 2-way set associative cache

    localparam CACHE_SIZE = 4;
    localparam SET_SIZE = 2;
    localparam INDEX_BITS = $clog2(CACHE_SIZE/SET_SIZE);
    localparam TAG_BITS = ADDR_W - INDEX_BITS - 4;

    wire [TAG_BITS-1:0] tag;
    wire [INDEX_BITS-1:0] index;
    wire [1:0] block_offset;

    assign tag = addr_true[ADDR_W-1 -: TAG_BITS];
    assign index = addr_true[ADDR_W-1-TAG_BITS -: INDEX_BITS];
    assign block_offset = addr_true[3:2];

    // reg [BIT_W*4-1:0] data_array [0:(CACHE_SIZE/SET_SIZE)-1][0:1];
    reg [BIT_W*4-1:0] data_array_0 [0:(CACHE_SIZE/SET_SIZE)-1];
    reg [BIT_W*4-1:0] data_array_1 [0:(CACHE_SIZE/SET_SIZE)-1];
    // reg [TAG_BITS-1:0] tag_array [0:(CACHE_SIZE/SET_SIZE)-1][0:1];
    reg [TAG_BITS-1:0] tag_array_0 [0:(CACHE_SIZE/SET_SIZE)-1];
    reg [TAG_BITS-1:0] tag_array_1 [0:(CACHE_SIZE/SET_SIZE)-1];
    // reg valid_array [0:(CACHE_SIZE/SET_SIZE)-1][0:1];
    reg valid_array_0 [0:(CACHE_SIZE/SET_SIZE)-1];
    reg valid_array_1 [0:(CACHE_SIZE/SET_SIZE)-1];
    reg lru_array [0:(CACHE_SIZE/SET_SIZE)-1];

    localparam S_IDLE = 2'b00;
    localparam S_WAIT_READ = 2'b01;
    localparam S_WRITE_MEM = 2'b10;

    reg [1:0] next_state;

    wire hit_way0, hit_way1, hit;

    // assign hit_way0 = valid_array[index][0] && (tag_array[index][0] == tag);
    assign hit_way0 = valid_array_0[index] && (tag_array_0[index] == tag);
    // assign hit_way1 = valid_array[index][1] && (tag_array[index][1] == tag);
    assign hit_way1 = valid_array_1[index] && (tag_array_1[index] == tag);
    assign hit = hit_way0 || hit_way1;

    wire victim_way;
    assign victim_way = lru_array[index];

    always @(*) begin
        o_proc_rdata = 0; 
        if (next_state == S_IDLE && i_proc_cen && !i_proc_wen && hit) begin
            if (hit_way0) begin
                // o_proc_rdata = data_array[index][0][block_offset*BIT_W +: BIT_W];
                o_proc_rdata = data_array_0[index][block_offset*BIT_W +: BIT_W];
            end else begin
                // o_proc_rdata = data_array[index][1][block_offset*BIT_W +: BIT_W];
                o_proc_rdata = data_array_1[index][block_offset*BIT_W +: BIT_W];
            end
            // $display("read hit %h", o_proc_rdata);
        end else if (next_state == S_WAIT_READ && !i_mem_stall) begin
            o_proc_rdata = i_mem_rdata[block_offset*BIT_W +: BIT_W];
        end
        
        if (next_state == S_IDLE) begin
            if (i_proc_cen && i_proc_wen) begin
                o_proc_stall = 1;
            end else if (i_proc_cen && !i_proc_wen && !hit) begin
                o_proc_stall = 1;
            end else begin
                o_proc_stall = 0;
            end
        end else if (next_state == S_WAIT_READ) begin
            if (!i_mem_stall) begin
                o_proc_stall = 0;
            end else begin
                o_proc_stall = 1;
            end
        end else if (next_state == S_WRITE_MEM) begin
            if (!i_mem_stall) begin
                o_proc_stall = 0;
            end else begin
                o_proc_stall = 1;
            end
        end else begin
            o_proc_stall = 0;
        end
    end

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            next_state <= S_IDLE;
            o_mem_cen <= 0;
            o_mem_wen <= 0;
        end else begin
            case (next_state)
                S_IDLE: begin
                    o_mem_cen <= 0;
                    o_mem_wen <= 0;
                    if (i_proc_cen && i_proc_wen) begin
                        o_mem_cen <= 1;
                        o_mem_wen <= 1; 
                        next_state <= S_WRITE_MEM;
                    end else if (i_proc_cen && !i_proc_wen && !hit) begin
                        o_mem_cen <= 1;
                        o_mem_wen <= 0; 
                        next_state <= S_WAIT_READ;
                    end 
                end
                S_WAIT_READ: begin
                    if (!i_mem_stall) begin
                        // $display("Read %h Data Returned from Memory for address %h", o_proc_rdata, addr_true);
                        next_state <= S_IDLE; 
                        o_mem_cen <= 0;
                        o_mem_wen <= 0;
                    end
                end
                S_WRITE_MEM: begin
                    if (!i_mem_stall) begin
                        next_state <= S_IDLE;
                        o_mem_cen <= 0;
                        o_mem_wen <= 0;
                    end
                end
            endcase
        end
    end

    integer i, j;
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            // o_proc_stall <= 0;
            o_cache_available <= 1;
            o_mem_addr <= 0;
            o_mem_wdata <= 0;
            for (i = 0; i < (CACHE_SIZE/SET_SIZE); i = i + 1) begin
                // for (j = 0; j < 2; j = j + 1) begin
                    // valid_array[i][j] <= 0;
                // end
                valid_array_0[i] <= 0;
                valid_array_1[i] <= 0;
                lru_array[i] <= 0;
            end
        end else begin
            if (next_state == S_IDLE && i_proc_cen && !i_proc_wen && !hit) begin
                // $display("Read Miss at address %h", addr_true);
                o_cache_available <= 1;
                o_mem_addr <= {tag, index, 4'b0000} + i_offset;
                o_mem_wdata <= 0;
            end else if (next_state == S_WAIT_READ && !i_mem_stall) begin
                if (victim_way == 0) begin
                    // data_array[index][0] <= i_mem_rdata;
                    // tag_array[index][0]  <= tag;
                    // valid_array[index][0] <= 1;
                    data_array_0[index] <= i_mem_rdata;
                    tag_array_0[index]  <= tag;
                    valid_array_0[index] <= 1;
                end else begin
                    // data_array[index][1] <= i_mem_rdata;
                    // tag_array[index][1]  <= tag;
                    // valid_array[index][1] <= 1;
                    data_array_1[index] <= i_mem_rdata;
                    tag_array_1[index]  <= tag;
                    valid_array_1[index] <= 1;
                end
                // $display("Cache Updated %h at index %h, way %b with tag %h", i_mem_rdata, index, victim_way, tag);
            end else if (next_state == S_IDLE && i_proc_cen && i_proc_wen && !i_mem_stall) begin
                // $display("Write %h Request at address %h", i_proc_wdata, addr_true);
                if (hit) begin
                    // $display("Write hit %h Complete at address %h", i_proc_wdata, addr_true);
                    if (hit_way0) begin
                        // data_array[index][0][block_offset*BIT_W +: BIT_W] <= i_proc_wdata;
                        data_array_0[index][block_offset*BIT_W +: BIT_W] <= i_proc_wdata;
                        lru_array[index] <= 1;
                        // valid_array[index][0] <= 1;
                        valid_array_0[index] <= 1;
                    end else begin
                        // data_array[index][1][block_offset*BIT_W +: BIT_W] <= i_proc_wdata;
                        data_array_1[index][block_offset*BIT_W +: BIT_W] <= i_proc_wdata;
                        lru_array[index] <= 0;
                        // valid_array[index][1] <= 1;
                        valid_array_1[index] <= 1;
                    end
                end 
                o_cache_available <= 0;
                o_mem_addr <= i_proc_addr;
                o_mem_wdata <= {96'b0,wdata_save[0+:BIT_W]};
            end
        end
    end

endmodule