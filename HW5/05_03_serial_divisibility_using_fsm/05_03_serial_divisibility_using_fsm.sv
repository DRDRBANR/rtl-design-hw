//----------------------------------------------------------------------------
// Example
//----------------------------------------------------------------------------

module serial_divisibility_by_3_using_fsm
(
  input  clk,
  input  rst,
  input  new_bit,
  output div_by_3
);

  // States
  enum logic[1:0]
  {
     mod_0 = 2'b00,
     mod_1 = 2'b01,
     mod_2 = 2'b10
  }
  state, new_state;

  // State transition logic
  always_comb
  begin
    new_state = state;

    // This lint warning is bogus because we assign the default value above
    // verilator lint_off CASEINCOMPLETE

    case (state)
      mod_0 : if(new_bit) new_state = mod_1;
              else        new_state = mod_0;
      mod_1 : if(new_bit) new_state = mod_0;
              else        new_state = mod_2;
      mod_2 : if(new_bit) new_state = mod_2;
              else        new_state = mod_1;
    endcase

    // verilator lint_on CASEINCOMPLETE

  end

  // Output logic
  assign div_by_3 = state == mod_0;

  // State update
  always_ff @ (posedge clk)
    if (rst)
      state <= mod_0;
    else
      state <= new_state;

endmodule

//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module serial_divisibility_by_5_using_fsm
(
  input  clk,
  input  rst,
  input  new_bit,
  output div_by_5
);

// States representing the current remainder modulo 5
  enum logic[2:0]
  {
      MOD_0 = 3'd0, // Remainder 0
      MOD_1 = 3'd1, // Remainder 1
      MOD_2 = 3'd2, // Remainder 2
      MOD_3 = 3'd3, // Remainder 3
      MOD_4 = 3'd4  // Remainder 4
  }
  state, new_state;

  // State transition logic
  // Formula: new_rem = (current_rem * 2 + new_bit) % 5
  always_comb
  begin
    new_state = state;

    // verilator lint_off CASEINCOMPLETE

    case (state)
      MOD_0: if (new_bit) new_state = MOD_1; // (0*2 + 1) % 5 = 1
             else         new_state = MOD_0; // (0*2 + 0) % 5 = 0

      MOD_1: if (new_bit) new_state = MOD_3; // (1*2 + 1) % 5 = 3
             else         new_state = MOD_2; // (1*2 + 0) % 5 = 2

      MOD_2: if (new_bit) new_state = MOD_0; // (2*2 + 1) % 5 = 5 -> 0
             else         new_state = MOD_4; // (2*2 + 0) % 5 = 4

      MOD_3: if (new_bit) new_state = MOD_2; // (3*2 + 1) % 5 = 7 -> 2
             else         new_state = MOD_1; // (3*2 + 0) % 5 = 6 -> 1

      MOD_4: if (new_bit) new_state = MOD_4; // (4*2 + 1) % 5 = 9 -> 4
             else         new_state = MOD_3; // (4*2 + 0) % 5 = 8 -> 3
    endcase

    // verilator lint_on CASEINCOMPLETE
  end

  // Output logic
  // The number is divisible by 5 if the current remainder is 0
  assign div_by_5 = (state == MOD_0);

  // State update
  always_ff @ (posedge clk)
    if (rst)
      state <= MOD_0;
    else
      state <= new_state;

endmodule
