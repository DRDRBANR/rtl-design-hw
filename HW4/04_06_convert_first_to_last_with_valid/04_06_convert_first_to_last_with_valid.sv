//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module conv_first_to_last_no_ready
# (
    parameter width = 8
)
(
    input                clock,
    input                reset,

    input                up_valid,
    input                up_first,
    input  [width - 1:0] up_data,

    output               down_valid,
    output               down_last,
    output [width - 1:0] down_data
);
    
    logic [width-1:0] saved_data;
    logic             has_saved_data; 

    
    always_ff @(posedge clock) begin
        if (reset) begin
            has_saved_data <= 1'b0;
            saved_data     <= '0;
        end
        else if (up_valid) begin
            saved_data     <= up_data;
            has_saved_data <= 1'b1;
        end
    end

    assign down_data = saved_data;
    assign down_valid = up_valid && has_saved_data;
    assign down_last = up_first;

endmodule
