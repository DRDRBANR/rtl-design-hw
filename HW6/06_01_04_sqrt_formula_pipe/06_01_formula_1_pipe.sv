//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------


module formula_1_pipe
(
    input         clk,
    input         rst,

    input         arg_vld,
    input  [31:0] a,
    input  [31:0] b,
    input  [31:0] c,

    output        res_vld,
    output [31:0] res
);

wire        sqrt_a_vld;
wire [15:0] sqrt_a_res; 

wire        sqrt_b_vld;
wire [15:0] sqrt_b_res;

wire        sqrt_c_vld;
wire [15:0] sqrt_c_res; 

logic        res_vld_reg;
logic [31:0] res_reg;

isqrt isqrt_inst_a (
        .clk   (clk),
        .rst   (rst),
        .x_vld (arg_vld),
        .x     (a),
        .y_vld (sqrt_a_vld),
        .y     (sqrt_a_res)
    );

isqrt isqrt_inst_b (
        .clk   (clk),
        .rst   (rst),
        .x_vld (arg_vld),
        .x     (b),
        .y_vld (sqrt_b_vld),
        .y     (sqrt_b_res)
    );


isqrt isqrt_inst_c (
        .clk   (clk),
        .rst   (rst),
        .x_vld (arg_vld),
        .x     (c),
        .y_vld (sqrt_c_vld),
        .y     (sqrt_c_res)
    );
        

always_ff @(posedge clk) begin
    if (rst) begin
        res_vld_reg <= 1'b0;
        res_reg <= '0;
    end else begin
        res_vld_reg <= sqrt_a_vld;
        if (sqrt_a_vld & sqrt_b_vld & sqrt_c_vld) begin
            res_reg <= 32'(sqrt_a_res) + 32'(sqrt_b_res) + 32'(sqrt_c_res);
        end    
    end
end

    // Task:
    //
    // Implement a pipelined module formula_1_pipe that computes the result
    // of the formula defined in the file formula_1_fn.svh.
    //
    // The requirements:
    //
    // 1. The module formula_1_pipe has to be pipelined.
    //
    // It should be able to accept a new set of arguments a, b and c
    // arriving at every clock cycle.
    //
    // It also should be able to produce a new result every clock cycle
    // with a fixed latency after accepting the arguments.
    //
    // 2. Your solution should instantiate exactly 3 instances
    // of a pipelined isqrt module, which computes the integer square root.
    //
    // 3. Your solution should save dynamic power by properly connecting
    // the valid bits.
    //
    // You can read the discussion of this problem
    // in the article by Yuri Panchul published in
    // FPGA-Systems Magazine :: FSM :: Issue ALFA (state_0)
    // You can download this issue from https://fpga-systems.ru/fsm#state_0


endmodule
