//----------------------------------------------------------------------------
// Example
//----------------------------------------------------------------------------

module serial_comparator_least_significant_first_using_fsm
(
  input  clk,
  input  rst,
  input  a,
  input  b,
  output a_less_b,
  output a_eq_b,
  output a_greater_b
);

  // States
  enum logic[2:0]
  {
     st_a_less_b    = 3'b100,
     st_equal       = 3'b010,
     st_a_greater_b = 3'b001
  }
  state, new_state;

  // State transition logic
  always_comb
  begin
    new_state = state;

    // This lint warning is bogus because we assign the default value above
    // verilator lint_off CASEINCOMPLETE

    case (state)
      st_equal       : if (~ a &   b) new_state = st_a_less_b;
                  else if (  a & ~ b) new_state = st_a_greater_b;
      st_a_less_b    : if (  a & ~ b) new_state = st_a_greater_b;
      st_a_greater_b : if (~ a &   b) new_state = st_a_less_b;
    endcase

    // verilator lint_on  CASEINCOMPLETE
  end

  // Output logic
  assign { a_less_b, a_eq_b, a_greater_b } = new_state;

  always_ff @ (posedge clk)
    if (rst)
      state <= st_equal;
    else
      state <= new_state;

endmodule

//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module serial_comparator_most_significant_first_using_fsm
(
  input  clk,
  input  rst,
  input  a,
  input  b,
  output a_less_b,
  output a_eq_b,
  output a_greater_b
);

 // Task:
  // Implement a serial comparator module similar to the previous exercise
  // but use the Finite State Machine to evaluate the result.
  // Most significant bits arrive first.

  // States
  enum logic[2:0]
  {
      ST_EQUAL       = 3'b010, // Currently Equal
      ST_A_LESS_B    = 3'b100, // Found a bit where A=0, B=1
      ST_A_GREATER_B = 3'b001  // Found a bit where A=1, B=0
  }
  state, new_state;

  // State transition logic
  always_comb
  begin
    new_state = state;

    // verilator lint_off CASEINCOMPLETE

    case (state)
      ST_EQUAL: 
        if      (~a &  b) new_state = ST_A_LESS_B;    // A=0, B=1 -> A < B
        else if ( a & ~b) new_state = ST_A_GREATER_B; // A=1, B=0 -> A > B
        // else (a == b) -> Stay in ST_EQUAL

      // In MSB-first comparison, once a difference is found,
      // lower bits cannot change the result. We latch the state.
      ST_A_LESS_B:    new_state = ST_A_LESS_B;
      ST_A_GREATER_B: new_state = ST_A_GREATER_B;
    endcase

    // verilator lint_on CASEINCOMPLETE
  end

  // Output logic
  // Using new_state to match the timing expectations (combinational reaction)
  assign { a_less_b, a_eq_b, a_greater_b } = new_state;

  // State update
  always_ff @ (posedge clk)
    if (rst)
      state <= ST_EQUAL;
    else
      state <= new_state;

endmodule
