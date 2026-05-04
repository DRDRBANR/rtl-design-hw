//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module formula_1_impl_2_fsm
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

    output logic        isqrt_1_x_vld,
    output logic [31:0] isqrt_1_x,

    input               isqrt_1_y_vld,
    input        [15:0] isqrt_1_y,

    output logic        isqrt_2_x_vld,
    output logic [31:0] isqrt_2_x,

    input               isqrt_2_y_vld,
    input        [15:0] isqrt_2_y
);

    // Task:
    // Implement a module that calculates the formula from the `formula_1_fn.svh` file
    // using two instances of the isqrt module in parallel.
    //
    // Design the FSM to calculate an answer and provide the correct `res` value
    //
    // You can read the discussion of this problem
    // in the article by Yuri Panchul published in
    // FPGA-Systems Magazine :: FSM :: Issue ALFA (state_0)
    // You can download this issue from https://fpga-systems.ru/fsm
// Task:
    // Implement a module that calculates the formula sum = sqrt(a) + sqrt(b) + sqrt(c)
    // using two instances of the isqrt module in parallel.

    enum logic [1:0]
    {
        st_idle    = 2'd0,
        st_wait_ab = 2'd1, // Wait for sqrt(a) and sqrt(b)
        st_wait_c  = 2'd2  // Wait for sqrt(c)
    }
    state, next_state;

    //------------------------------------------------------------------------
    // State transition logic
    //------------------------------------------------------------------------
    always_comb
    begin
        next_state = state;

        case (state)
            st_idle    : if (arg_vld)       next_state = st_wait_ab;
            // Since we start both modules simultaneously, they finish simultaneously.
            // We check isqrt_1_y_vld, assuming isqrt_2_y_vld is also high.
            st_wait_ab : if (isqrt_1_y_vld) next_state = st_wait_c;
            st_wait_c  : if (isqrt_1_y_vld) next_state = st_idle;
            default    :                    next_state = st_idle;
        endcase
    end

    //------------------------------------------------------------------------
    // State update
    //------------------------------------------------------------------------
    always_ff @ (posedge clk)
        if (rst)
            state <= st_idle;
        else
            state <= next_state;

    //------------------------------------------------------------------------
    // Datapath: Control ISQRT inputs
    //------------------------------------------------------------------------
    
    // ISQRT 1 Control (Calculates A, then C)
    always_comb
    begin
        isqrt_1_x_vld = '0;
        isqrt_1_x     = 'x;

        case (state)
            st_idle: 
            begin
                isqrt_1_x_vld = arg_vld;
                isqrt_1_x     = a;
            end
            
            st_wait_ab:
            begin
                // Immediately start C when A and B finish
                isqrt_1_x_vld = isqrt_1_y_vld;
                isqrt_1_x     = c;
            end
        endcase
    end

    // ISQRT 2 Control (Calculates B only)
    always_comb
    begin
        isqrt_2_x_vld = '0;
        isqrt_2_x     = 'x;

        case (state)
            st_idle:
            begin
                isqrt_2_x_vld = arg_vld;
                isqrt_2_x     = b;
            end
            // Module 2 is not used in later states
        endcase
    end

    //------------------------------------------------------------------------
    // Datapath: Result accumulation
    //------------------------------------------------------------------------
    
    always_ff @ (posedge clk)
    begin
        if (state == st_idle) begin
            // Reset accumulator or load initial 0
            res <= '0;
        end
        else if (state == st_wait_ab && isqrt_1_y_vld) begin
            // Add sqrt(a) + sqrt(b)
            res <= isqrt_1_y + isqrt_2_y;
        end
        else if (state == st_wait_c && isqrt_1_y_vld) begin
            // Add sqrt(c)
            res <= res + isqrt_1_y;
        end
    end

    // Valid output logic
    always_ff @ (posedge clk)
        if (rst)
            res_vld <= '0;
        else
            // Output valid when the last calculation (C) finishes
            res_vld <= (state == st_wait_c && isqrt_1_y_vld);

endmodule

