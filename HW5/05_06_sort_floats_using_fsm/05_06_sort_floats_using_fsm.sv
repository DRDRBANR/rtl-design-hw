//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module sort_floats_using_fsm (
    input                          clk,
    input                          rst,

    input                          valid_in,
    input        [0:2][FLEN - 1:0] unsorted,

    output logic                   valid_out,
    output logic [0:2][FLEN - 1:0] sorted,
    output logic                   err,
    output                         busy,

    // f_less_or_equal interface
    output logic      [FLEN - 1:0] f_le_a,
    output logic      [FLEN - 1:0] f_le_b,
    input                          f_le_res,
    input                          f_le_err
);

  // Task:
    // Implement a module that accepts three Floating-Point numbers and outputs them in the increasing order using FSM.
    // Algorithm: Bubble sort sequence for 3 elements: (0-1), (1-2), (0-1).

    // Internal registers to hold the values during sorting
    logic [0:2][FLEN - 1:0] r_vals;
    
    // States
    enum logic [1:0] {
        ST_IDLE   = 2'd0, // Wait for input, perform Compare 0-1 immediately
        ST_COMP_2 = 2'd1, // Compare 1-2
        ST_COMP_3 = 2'd2, // Compare 0-1 (final)
        ST_DONE   = 2'd3  // Output result
    } state, next_state;

    // Error flag register
    logic r_err;

    //------------------------------------------------------------------------
    // State Transition Logic
    //------------------------------------------------------------------------
    always_comb begin
        next_state = state;
        case (state)
            ST_IDLE:   if (valid_in) next_state = ST_COMP_2;
            ST_COMP_2: next_state = ST_COMP_3;
            ST_COMP_3: next_state = ST_DONE;
            ST_DONE:   next_state = ST_IDLE; 
        endcase
    end

    //------------------------------------------------------------------------
    // Datapath & FSM Update
    //------------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (rst) begin
            state <= ST_IDLE;
            r_err <= 1'b0;
            // r_vals can be undefined on reset
        end else begin
            state <= next_state;

            case (state)
                ST_IDLE: begin
                    if (valid_in) begin
                        // Load inputs.
                        // OPTIMIZATION: Use the result of the first comparison (unsorted[0] vs unsorted[1])
                        // immediately to save a cycle.
                        r_vals[2] <= unsorted[2];
                        
                        // If err is high, we capture it.
                        // f_le_res is 1 if (a <= b). If (a > b) -> swap.
                        if (f_le_res) begin 
                            // a <= b, keep order
                            r_vals[0] <= unsorted[0];
                            r_vals[1] <= unsorted[1];
                        end else begin
                            // a > b, swap
                            r_vals[0] <= unsorted[1];
                            r_vals[1] <= unsorted[0];
                        end
                        
                        r_err <= f_le_err;
                    end
                end

                ST_COMP_2: begin
                    // Comparing r_vals[1] and r_vals[2]
                    r_vals[0] <= r_vals[0]; // unchanged
                    
                    if (f_le_res) begin
                        // 1 <= 2, keep
                        r_vals[1] <= r_vals[1];
                        r_vals[2] <= r_vals[2];
                    end else begin
                        // 1 > 2, swap
                        r_vals[1] <= r_vals[2];
                        r_vals[2] <= r_vals[1];
                    end

                    // Accumulate error (sticky)
                    if (f_le_err) r_err <= 1'b1;
                end

                ST_COMP_3: begin
                    // Comparing r_vals[0] and r_vals[1] (Final pass)
                    r_vals[2] <= r_vals[2]; // unchanged (already max)
                    
                    if (f_le_res) begin
                        r_vals[0] <= r_vals[0];
                        r_vals[1] <= r_vals[1];
                    end else begin
                        r_vals[0] <= r_vals[1];
                        r_vals[1] <= r_vals[0];
                    end

                    if (f_le_err) r_err <= 1'b1;
                end
                
                ST_DONE: begin
                    // Reset error flag for next run if needed, or keep until idle
                    if (valid_in) r_err <= 1'b0; 
                end
            endcase
        end
    end

    //------------------------------------------------------------------------
    // Comparator Interface (Muxing inputs based on state)
    //------------------------------------------------------------------------
    always_comb begin
        // Default
        f_le_a = '0;
        f_le_b = '0;

        case (state)
            ST_IDLE: begin
                // In IDLE, if valid_in is present, we speculatively compare inputs
                f_le_a = unsorted[0];
                f_le_b = unsorted[1];
            end
            
            ST_COMP_2: begin
                // Compare internal regs 1 and 2
                f_le_a = r_vals[1];
                f_le_b = r_vals[2];
            end
            
            ST_COMP_3: begin
                // Compare internal regs 0 and 1 again
                f_le_a = r_vals[0];
                f_le_b = r_vals[1];
            end
            
            default: begin
                // Don't care
                f_le_a = 'x;
                f_le_b = 'x;
            end
        endcase
    end

    //------------------------------------------------------------------------
    // Outputs
    //------------------------------------------------------------------------
    assign busy      = (state != ST_IDLE);
    assign valid_out = (state == ST_DONE);
    
    // In case of error, values can be arbitrary , 
    // but the error flag must be set.
    assign sorted    = r_vals;
    assign err       = r_err;

endmodule
