//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module formula_2_fsm
(
    input               clk,
    input               rst,

    input               arg_vld,
    input        [31:0] a,
    input        [31:0] b,
    input        [31:0] c,

    output logic        res_vld,
    output logic [31:0] res,

    // isqrt interface

    output logic        isqrt_x_vld,
    output logic [31:0] isqrt_x,

    input               isqrt_y_vld,
    input        [15:0] isqrt_y
);

    // Task:
    //
    // Implement a module that calculates the formula from the `formula_2_fn.svh` file
    // using only one instance of the isqrt module.
    //
    // Design the FSM to calculate answer step-by-step and provide the correct `res` value
    //
    // You can read the discussion of this problem
    // in the article by Yuri Panchul published in
    // FPGA-Systems Magazine :: FSM :: Issue ALFA (state_0)
    // You can download this issue from https://fpga-systems.ru/fsm
enum logic [1:0]
    {
        ST_IDLE   = 2'd0,
        ST_WAIT_C = 2'd1, // Waiting for sqrt(c)
        ST_WAIT_B = 2'd2, // Waiting for sqrt(b + result_c)
        ST_WAIT_A = 2'd3  // Waiting for sqrt(a + result_b)
    }
    state, next_state;

    //------------------------------------------------------------------------
    // State transition logic
    //------------------------------------------------------------------------
    always_comb
    begin
        next_state = state;

        case (state)
            ST_IDLE:   
                if (arg_vld)       next_state = ST_WAIT_C;
            
            ST_WAIT_C: 
                if (isqrt_y_vld)   next_state = ST_WAIT_B;
            
            ST_WAIT_B: 
                if (isqrt_y_vld)   next_state = ST_WAIT_A;
            
            ST_WAIT_A: 
                if (isqrt_y_vld)   next_state = ST_IDLE;
                
            default:               next_state = ST_IDLE;
        endcase
    end

    //------------------------------------------------------------------------
    // State update
    //------------------------------------------------------------------------
    always_ff @ (posedge clk)
        if (rst)
            state <= ST_IDLE;
        else
            state <= next_state;

    //------------------------------------------------------------------------
    // Datapath: Control ISQRT inputs
    //------------------------------------------------------------------------
    always_comb
    begin
        // Default values
        isqrt_x_vld = '0;
        isqrt_x     = 'x;

        case (state)
            ST_IDLE:
            begin
                // Start step 1: sqrt(c)
                if (arg_vld) begin
                    isqrt_x_vld = 1'b1;
                    isqrt_x     = c;
                end
            end

            ST_WAIT_C:
            begin
                // Start step 2: sqrt(b + result_from_step_1)
                // We chain the valid signal: as soon as C is done, we start B
                if (isqrt_y_vld) begin
                    isqrt_x_vld = 1'b1;
                    isqrt_x     = b + isqrt_y;
                end
            end

            ST_WAIT_B:
            begin
                // Start step 3: sqrt(a + result_from_step_2)
                if (isqrt_y_vld) begin
                    isqrt_x_vld = 1'b1;
                    isqrt_x     = a + isqrt_y;
                end
            end
            
            // In ST_WAIT_A we just wait for the final result, no new calc to start.
        endcase
    end

    //------------------------------------------------------------------------
    // Output Result Logic
    //------------------------------------------------------------------------
    
    // Capture the valid signal for the final result
    always_ff @ (posedge clk)
        if (rst)
            res_vld <= '0;
        else
            // Result is valid when the last stage (A) finishes
            res_vld <= (state == ST_WAIT_A && isqrt_y_vld);

    // Capture the data
    always_ff @ (posedge clk)
        if (state == ST_WAIT_A && isqrt_y_vld)
            res <= isqrt_y; // The result of sqrt(a + ...) is the final answer

endmodule

