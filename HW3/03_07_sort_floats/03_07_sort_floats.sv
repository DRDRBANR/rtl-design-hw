//----------------------------------------------------------------------------
// Example
//----------------------------------------------------------------------------

module sort_two_floats_ab (
    input        [FLEN - 1:0] a,
    input        [FLEN - 1:0] b,

    output logic [FLEN - 1:0] res0,
    output logic [FLEN - 1:0] res1,
    output                    err
);

    logic a_less_or_equal_b;

    f_less_or_equal i_floe (
        .a   ( a                 ),
        .b   ( b                 ),
        .res ( a_less_or_equal_b ),
        .err ( err               )
    );

    always_comb begin : a_b_compare
        if ( a_less_or_equal_b ) begin
            res0 = a;
            res1 = b;
        end
        else
        begin
            res0 = b;
            res1 = a;
        end
    end

endmodule

//----------------------------------------------------------------------------
// Example - different style
//----------------------------------------------------------------------------

module sort_two_floats_array
(
    input        [0:1][FLEN - 1:0] unsorted,
    output logic [0:1][FLEN - 1:0] sorted,
    output                         err
);

    logic u0_less_or_equal_u1;

    f_less_or_equal i_floe
    (
        .a   ( unsorted [0]        ),
        .b   ( unsorted [1]        ),
        .res ( u0_less_or_equal_u1 ),
        .err ( err                 )
    );

    always_comb
        if (u0_less_or_equal_u1)
            sorted = unsorted;
        else
              {   sorted [0],   sorted [1] }
            = { unsorted [1], unsorted [0] };

endmodule

//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module sort_three_floats (
    input        [0:2][FLEN - 1:0] unsorted,
    output logic [0:2][FLEN - 1:0] sorted,
    output                         err
);

    // Task:
    // Implement a module that accepts three Floating-Point numbers and outputs them in the increasing order.
    // The module should be combinational with zero latency.
    // The solution can use up to three instances of the "f_less_or_equal" module.
    //
    // Notes:
    // res0 must be less or equal to the res1
    // res1 must be less or equal to the res2
    //
    // The FLEN parameter is defined in the "import/preprocessed/cvw/config-shared.vh" file
    // and usually equal to the bit width of the double-precision floating-point number, FP64, 64 bits.
    logic [0:2][FLEN - 1:0] s01;   // после сравнения пары (0,1)
    logic [0:2][FLEN - 1:0] s012;  // после сравнения пары (1,2)

    logic cmp01_stage1;  // unsorted[0] <= unsorted[1]
    logic cmp12_stage2;  // s01[1]     <= s01[2]
    logic cmp01_stage3;  // s012[0]    <= s012[1]

    logic err01, err12, err03;

    f_less_or_equal i_cmp01_stage1 
    (
        .a   ( unsorted[0]   ),
        .b   ( unsorted[1]   ),
        .res ( cmp01_stage1  ),
        .err ( err01         )
    );

    always_comb begin : stage1_reorder
        if (cmp01_stage1) begin
            s01[0] = unsorted[0];
            s01[1] = unsorted[1];
        end
        else begin
            s01[0] = unsorted[1];
            s01[1] = unsorted[0];
        end

        s01[2] = unsorted[2];
    end

    f_less_or_equal i_cmp12_stage2 
    (
        .a   ( s01[1]      ),
        .b   ( s01[2]      ),
        .res ( cmp12_stage2),
        .err ( err12       )
    );

    always_comb begin : stage2_reorder
        s012[0] = s01[0];

        if (cmp12_stage2) begin
            s012[1] = s01[1];
            s012[2] = s01[2];
        end
        else begin
            s012[1] = s01[2];
            s012[2] = s01[1];
        end
    end

    f_less_or_equal i_cmp01_stage3 
    (
        .a   ( s012[0]      ),
        .b   ( s012[1]      ),
        .res ( cmp01_stage3 ),
        .err ( err03        )
    );

    always_comb begin : stage3_reorder
        if (cmp01_stage3) begin
            sorted[0] = s012[0];
            sorted[1] = s012[1];
        end
        else begin
            sorted[0] = s012[1];
            sorted[1] = s012[0];
        end

        sorted[2] = s012[2];
    end

    assign err = err01 | err12 | err03;
    
endmodule
