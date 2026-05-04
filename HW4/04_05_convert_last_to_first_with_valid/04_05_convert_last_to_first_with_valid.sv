//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module conv_last_to_first
# (
    parameter width = 8
)
(
    input                clock,
    input                reset,

    input                up_valid,
    input                up_last,
    input  [width - 1:0] up_data,

    output               down_valid,
    output               down_first,
    output [width - 1:0] down_data
);

    assign down_data  = up_data;
    assign down_valid = up_valid;


    logic flag_first;


    assign down_first = flag_first;


    always_ff @(posedge clock) begin
        if (reset) begin

            flag_first <= 1'b1;
        end
        else if (up_valid) begin

            flag_first <= up_last;
        end
    end

endmodule
