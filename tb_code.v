`timescale 1ns/1ps
module alu_v2_tb;
parameter WIDTH = 8;
parameter RANDOM_ONLY = 0;

reg [WIDTH-1:0] a;
reg [WIDTH-1:0] b;
reg [4:0] op;

wire [WIDTH-1:0] result;
wire carry;
wire zero;
wire overflow;
wire negative;
wire [WIDTH-1:0] mul_high;
wire [WIDTH-1:0] div_remainder;
wire div_by_zero;

integer pass_count = 0;
integer fail_count = 0;

reg [WIDTH-1:0] expected_result;
reg [WIDTH-1:0] expected_mul_high;
reg [WIDTH-1:0] expected_div_remainder;

reg expected_carry;
reg expected_overflow;
reg expected_zero;
reg expected_negative;
reg expected_div_by_zero;

reg [2*WIDTH-1:0] expected_product;
reg [WIDTH-1:0] sub_result_ref;

integer unsigned_a_ref;
integer unsigned_b_ref;
integer unsigned_sum_ref;

integer signed_a_ref;
integer signed_b_ref;
integer signed_product_ref;

integer shift_ref;
integer rotate_ref;

integer random_op;
integer iteration = 0;

alu_v2 #(.WIDTH(WIDTH)) DUT (
    .a(a),
    .b(b),
    .op(op),
    .result(result),
    .carry(carry),
    .zero(zero),
    .overflow(overflow),
    .negative(negative),
    .mul_high(mul_high),
    .div_remainder(div_remainder),
    .div_by_zero(div_by_zero)
);

task check;

input [WIDTH-1:0] a_in;
input [WIDTH-1:0] b_in;
input [4:0] op_in;

input [WIDTH-1:0] result_expected;
input carry_expected;
input zero_expected;
input overflow_expected;
input negative_expected;
input [WIDTH-1:0] mul_high_expected;
input [WIDTH-1:0] div_remainder_expected;
input div_by_zero_expected;

begin

    a  = a_in;
    b  = b_in;
    op = op_in;

    #10;

    if ((result_expected == result) &&
        (carry_expected == carry) &&
        (zero_expected == zero) &&
        (overflow_expected == overflow) &&
        (negative_expected == negative) &&
        (mul_high_expected == mul_high) &&
        (div_remainder_expected == div_remainder) &&
        (div_by_zero_expected == div_by_zero))
    begin
        $display(
        "Pass as: RESULT=%b, CARRY=%b, ZERO=%b, OVERFLOW=%b, NEGATIVE=%b, MUL_HIGH=%b, DIV_REMAINDER=%b, DIV_BY_ZERO=%b",
        result, carry, zero, overflow, negative, mul_high, div_remainder, div_by_zero
        );
        pass_count += 1;
    end
    else
    begin

        $display(
        "Expected : RESULT=%b CARRY=%b ZERO=%b OVERFLOW=%b NEGATIVE=%b, MUL_HIGH=%b, DIV_REMAINDER=%b, DIV_BY_ZERO=%b",
        result_expected,
        carry_expected,
        zero_expected,
        overflow_expected,
        negative_expected,
        mul_high_expected,
        div_remainder_expected,
        div_by_zero_expected
        );

        $display(
        "Received : RESULT=%b CARRY=%b ZERO=%b OVERFLOW=%b NEGATIVE=%b, MUL_HIGH=%b, DIV_REMAINDER=%b, DIV_BY_ZERO=%b",
        result,
        carry,
        zero,
        overflow,
        negative,
        mul_high,
        div_remainder,
        div_by_zero
        );
        fail_count += 1;

    end
end

endtask


initial begin
if (!RANDOM_ONLY)
begin
//-----------------------------------------------------
// ADDITION TESTS
//-----------------------------------------------------

// Normal Cases
check(8'h06,8'h07,5'b00000,8'h0D,1'b0,1'b0,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'h20,8'h10,5'b00000,8'h30,1'b0,1'b0,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'h01,8'h02,5'b00000,8'h03,1'b0,1'b0,1'b0,1'b0,8'h00,8'h00,1'b0);

// Zero
check(8'h00,8'h00,5'b00000,8'h00,1'b0,1'b1,1'b0,1'b0,8'h00,8'h00,1'b0);

// Carry Generation
check(8'hFF,8'h01,5'b00000,8'h00,1'b1,1'b1,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'hFE,8'h02,5'b00000,8'h00,1'b1,1'b1,1'b0,1'b0,8'h00,8'h00,1'b0);

// Positive Overflow
check(8'h7F,8'h01,5'b00000,8'h80,1'b0,1'b0,1'b1,1'b1,8'h00,8'h00,1'b0);
check(8'h40,8'h40,5'b00000,8'h80,1'b0,1'b0,1'b1,1'b1,8'h00,8'h00,1'b0);

// Negative Overflow
check(8'h80,8'h80,5'b00000,8'h00,1'b1,1'b1,1'b1,1'b0,8'h00,8'h00,1'b0);

// Boundary
check(8'h7E,8'h01,5'b00000,8'h7F,1'b0,1'b0,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'h01,8'hFE,5'b00000,8'hFF,1'b0,1'b0,1'b0,1'b1,8'h00,8'h00,1'b0);
check(8'hAA,8'h55,5'b00000,8'hFF,1'b0,1'b0,1'b0,1'b1,8'h00,8'h00,1'b0);


//-----------------------------------------------------
// SUBTRACTION TESTS
//-----------------------------------------------------

// Normal Cases
check(8'h07,8'h03,5'b00001,8'h04,1'b0,1'b0,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'h20,8'h10,5'b00001,8'h10,1'b0,1'b0,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'h03,8'h01,5'b00001,8'h02,1'b0,1'b0,1'b0,1'b0,8'h00,8'h00,1'b0);

// Zero
check(8'h05,8'h05,5'b00001,8'h00,1'b0,1'b1,1'b0,1'b0,8'h00,8'h00,1'b0);

// Borrow Cases
check(8'h03,8'h07,5'b00001,8'hFC,1'b1,1'b0,1'b0,1'b1,8'h00,8'h00,1'b0);
check(8'h00,8'h01,5'b00001,8'hFF,1'b1,1'b0,1'b0,1'b1,8'h00,8'h00,1'b0);

// Positive Overflow
check(8'h80,8'h01,5'b00001,8'h7F,1'b0,1'b0,1'b1,1'b0,8'h00,8'h00,1'b0);

// Negative Overflow
check(8'h7F,8'hFF,5'b00001,8'h80,1'b1,1'b0,1'b1,1'b1,8'h00,8'h00,1'b0);

// Boundary
check(8'h01,8'h00,5'b00001,8'h01,1'b0,1'b0,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'hFF,8'h01,5'b00001,8'hFE,1'b0,1'b0,1'b0,1'b1,8'h00,8'h00,1'b0);
check(8'hAA,8'h55,5'b00001,8'h55,1'b0,1'b0,1'b1,1'b0,8'h00,8'h00,1'b0);
check(8'h55,8'hAA,5'b00001,8'hAB,1'b1,1'b0,1'b1,1'b1,8'h00,8'h00,1'b0);


//-----------------------------------------------------
// AND TESTS
//-----------------------------------------------------

check(8'hAA,8'hCC,5'b00010,8'h88,1'b0,1'b0,1'b0,1'b1,8'h00,8'h00,1'b0);
check(8'h0F,8'hF0,5'b00010,8'h00,1'b0,1'b1,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'hFF,8'hFF,5'b00010,8'hFF,1'b0,1'b0,1'b0,1'b1,8'h00,8'h00,1'b0);
check(8'h00,8'hFF,5'b00010,8'h00,1'b0,1'b1,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'h80,8'h80,5'b00010,8'h80,1'b0,1'b0,1'b0,1'b1,8'h00,8'h00,1'b0);


//-----------------------------------------------------
// OR TESTS
//-----------------------------------------------------

check(8'hAA,8'h55,5'b00011,8'hFF,1'b0,1'b0,1'b0,1'b1,8'h00,8'h00,1'b0);
check(8'h20,8'h04,5'b00011,8'h24,1'b0,1'b0,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'h00,8'h00,5'b00011,8'h00,1'b0,1'b1,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'h80,8'h01,5'b00011,8'h81,1'b0,1'b0,1'b0,1'b1,8'h00,8'h00,1'b0);
check(8'hFF,8'h00,5'b00011,8'hFF,1'b0,1'b0,1'b0,1'b1,8'h00,8'h00,1'b0);


//-----------------------------------------------------
// XOR TESTS
//-----------------------------------------------------

check(8'hAA,8'h55,5'b00100,8'hFF,1'b0,1'b0,1'b0,1'b1,8'h00,8'h00,1'b0);
check(8'hCC,8'hAA,5'b00100,8'h66,1'b0,1'b0,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'hFF,8'hFF,5'b00100,8'h00,1'b0,1'b1,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'h80,8'h80,5'b00100,8'h00,1'b0,1'b1,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'h00,8'hFF,5'b00100,8'hFF,1'b0,1'b0,1'b0,1'b1,8'h00,8'h00,1'b0);


//-----------------------------------------------------
// NOT TESTS
//-----------------------------------------------------

check(8'hAA,8'h00,5'b00101,8'h55,1'b0,1'b0,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'hFF,8'h00,5'b00101,8'h00,1'b0,1'b1,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'h00,8'h00,5'b00101,8'hFF,1'b0,1'b0,1'b0,1'b1,8'h00,8'h00,1'b0);
check(8'h80,8'h00,5'b00101,8'h7F,1'b0,1'b0,1'b0,1'b0,8'h00,8'h00,1'b0);
check(8'h7F,8'h00,5'b00101,8'h80,1'b0,1'b0,1'b0,1'b1,8'h00,8'h00,1'b0);


// ==========================================
// INC (00110)
// ==========================================

check(8'h05, 8'h00, 5'b00110, 8'h06, 0, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'h00, 8'h00, 5'b00110, 8'h01, 0, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'h7F, 8'h00, 5'b00110, 8'h80, 0, 0, 1, 1, 8'h00, 8'h00, 0);
check(8'hFF, 8'h00, 5'b00110, 8'h00, 1, 1, 0, 0, 8'h00, 8'h00, 0);
check(8'h80, 8'h00, 5'b00110, 8'h81, 0, 0, 0, 1, 8'h00, 8'h00, 0);


// ==========================================
// DEC (00111)
// ==========================================

check(8'h05, 8'h00, 5'b00111, 8'h04, 0, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'h01, 8'h00, 5'b00111, 8'h00, 0, 1, 0, 0, 8'h00, 8'h00, 0);
check(8'h00, 8'h00, 5'b00111, 8'hFF, 1, 0, 0, 1, 8'h00, 8'h00, 0);
check(8'h80, 8'h00, 5'b00111, 8'h7F, 0, 0, 1, 0, 8'h00, 8'h00, 0);
check(8'hFF, 8'h00, 5'b00111, 8'hFE, 0, 0, 0, 1, 8'h00, 8'h00, 0);


// ==========================================
// SLT - SIGNED LESS THAN (01000)
// ==========================================

check(8'h05, 8'h0A, 5'b01000, 8'h01, 1, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'h0A, 8'h05, 5'b01000, 8'h00, 0, 1, 0, 0, 8'h00, 8'h00, 0);
check(8'hFF, 8'h01, 5'b01000, 8'h01, 0, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'h80, 8'h7F, 5'b01000, 8'h01, 0, 0, 1, 0, 8'h00, 8'h00, 0);
check(8'h7F, 8'h80, 5'b01000, 8'h00, 1, 1, 1, 0, 8'h00, 8'h00, 0);
check(8'h80, 8'hFF, 5'b01000, 8'h01, 1, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'h7F, 8'h01, 5'b01000, 8'h00, 0, 1, 0, 0, 8'h00, 8'h00, 0);


// ==========================================
// SLTU - UNSIGNED LESS THAN (01001)
// ==========================================

check(8'h05, 8'h0A, 5'b01001, 8'h01, 1, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'h0A, 8'h05, 5'b01001, 8'h00, 0, 1, 0, 0, 8'h00, 8'h00, 0);
check(8'hFF, 8'h01, 5'b01001, 8'h00, 0, 1, 0, 0, 8'h00, 8'h00, 0);
check(8'h80, 8'h7F, 5'b01001, 8'h00, 0, 1, 0, 0, 8'h00, 8'h00, 0);
check(8'h7F, 8'h80, 5'b01001, 8'h01, 1, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'h00, 8'hFF, 5'b01001, 8'h01, 1, 0, 0, 0, 8'h00, 8'h00, 0);


// ==========================================
// CMP (01010)
// ==========================================

check(8'h05, 8'h03, 5'b01010, 8'h02, 0, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'h03, 8'h05, 5'b01010, 8'hFE, 1, 0, 0, 1, 8'h00, 8'h00, 0);
check(8'h05, 8'h05, 5'b01010, 8'h00, 0, 1, 0, 0, 8'h00, 8'h00, 0);
check(8'h7F, 8'hFF, 5'b01010, 8'h80, 1, 0, 1, 1, 8'h00, 8'h00, 0);
check(8'h80, 8'h01, 5'b01010, 8'h7F, 0, 0, 1, 0, 8'h00, 8'h00, 0);
check(8'h00, 8'h01, 5'b01010, 8'hFF, 1, 0, 0, 1, 8'h00, 8'h00, 0);

// ==========================================
// LSL - LOGICAL SHIFT LEFT (01011)
// ==========================================

check(8'h81, 8'h00, 5'b01011, 8'h81, 0, 0, 0, 1, 8'h00, 8'h00, 0);
check(8'h81, 8'h01, 5'b01011, 8'h02, 1, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'h12, 8'h03, 5'b01011, 8'h90, 0, 0, 0, 1, 8'h00, 8'h00, 0);
check(8'hFF, 8'h08, 5'b01011, 8'h00, 0, 1, 0, 0, 8'h00, 8'h00, 0);
check(8'h81, 8'h07, 5'b01011, 8'h80, 0, 0, 0, 1, 8'h00, 8'h00, 0);


// ==========================================
// RSL - LOGICAL SHIFT RIGHT (01100)
// ==========================================

check(8'h81, 8'h00, 5'b01100, 8'h81, 0, 0, 0, 1, 8'h00, 8'h00, 0);
check(8'h81, 8'h01, 5'b01100, 8'h40, 1, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'h96, 8'h03, 5'b01100, 8'h12, 1, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'hFF, 8'h08, 5'b01100, 8'h00, 0, 1, 0, 0, 8'h00, 8'h00, 0);
check(8'h81, 8'h07, 5'b01100, 8'h01, 0, 0, 0, 0, 8'h00, 8'h00, 0);


// ==========================================
// ASR - ARITHMETIC SHIFT RIGHT (01101)
// ==========================================

check(8'h81, 8'h00, 5'b01101, 8'h81, 0, 0, 0, 1, 8'h00, 8'h00, 0);
check(8'h81, 8'h01, 5'b01101, 8'hC0, 1, 0, 0, 1, 8'h00, 8'h00, 0);
check(8'h7F, 8'h01, 5'b01101, 8'h3F, 1, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'hFF, 8'h08, 5'b01101, 8'hFF, 0, 0, 0, 1, 8'h00, 8'h00, 0);
check(8'h81, 8'h07, 5'b01101, 8'hFF, 0, 0, 0, 1, 8'h00, 8'h00, 0);


// ==========================================
// ROL - ROTATE LEFT (01110)
// ==========================================

check(8'h81, 8'h00, 5'b01110, 8'h81, 0, 0, 0, 1, 8'h00, 8'h00, 0);
check(8'h81, 8'h01, 5'b01110, 8'h03, 1, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'h96, 8'h03, 5'b01110, 8'hB4, 0, 0, 0, 1, 8'h00, 8'h00, 0);
check(8'h81, 8'h08, 5'b01110, 8'h81, 0, 0, 0, 1, 8'h00, 8'h00, 0);


// ==========================================
// ROR - ROTATE RIGHT (01111)
// ==========================================

check(8'h81, 8'h00, 5'b01111, 8'h81, 0, 0, 0, 1, 8'h00, 8'h00, 0);
check(8'h81, 8'h01, 5'b01111, 8'hC0, 1, 0, 0, 1, 8'h00, 8'h00, 0);
check(8'h96, 8'h03, 5'b01111, 8'hD2, 1, 0, 0, 1, 8'h00, 8'h00, 0);
check(8'h81, 8'h08, 5'b01111, 8'h81, 0, 0, 0, 1, 8'h00, 8'h00, 0);

// MUL
check(8'h03, 8'h05, 5'b10000, 8'h0F, 0, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'hFF, 8'h02, 5'b10000, 8'hFE, 1, 0, 1, 1, 8'h01, 8'h00, 0);
check(8'h10, 8'h10, 5'b10000, 8'h00, 1, 1, 1, 0, 8'h01, 8'h00, 0);
check(8'h00, 8'hFF, 5'b10000, 8'h00, 0, 1, 0, 0, 8'h00, 8'h00, 0);
check(8'hFF, 8'hFF, 5'b10000, 8'h01, 1, 0, 1, 0, 8'hFE, 8'h00, 0);
check(8'h80, 8'h02, 5'b10000, 8'h00, 1, 1, 1, 0, 8'h01, 8'h00, 0);

// MULS
check(8'h03, 8'h05, 5'b10001, 8'h0F, 0, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'hFE, 8'h03, 5'b10001, 8'hFA, 0, 0, 0, 1, 8'hFF, 8'h00, 0);
check(8'h80, 8'h01, 5'b10001, 8'h80, 0, 0, 0, 1, 8'hFF, 8'h00, 0);
check(8'h80, 8'hFF, 5'b10001, 8'h80, 1, 0, 1, 1, 8'h00, 8'h00, 0);
check(8'h7F, 8'h02, 5'b10001, 8'hFE, 1, 0, 1, 1, 8'h00, 8'h00, 0);
check(8'hF0, 8'h10, 5'b10001, 8'h00, 1, 1, 1, 0, 8'hFF, 8'h00, 0);
check(8'hFF, 8'hFF, 5'b10001, 8'h01, 0, 0, 0, 0, 8'h00, 8'h00, 0);

// DIVU
check(8'h0A, 8'h03, 5'b10010, 8'h03, 0, 0, 0, 0, 8'h00, 8'h01, 0);
check(8'hFF, 8'h02, 5'b10010, 8'h7F, 0, 0, 0, 0, 8'h00, 8'h01, 0);
check(8'h00, 8'h05, 5'b10010, 8'h00, 0, 1, 0, 0, 8'h00, 8'h00, 0);
check(8'hFF, 8'hFF, 5'b10010, 8'h01, 0, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'h05, 8'h0A, 5'b10010, 8'h00, 0, 1, 0, 0, 8'h00, 8'h05, 0);
check(8'h64, 8'h0A, 5'b10010, 8'h0A, 0, 0, 0, 0, 8'h00, 8'h00, 0);
check(8'h55, 8'h00, 5'b10010, 8'h00, 0, 1, 0, 0, 8'h00, 8'h00, 1);

// DIV
check(8'h0A, 8'h03, 5'b10011, 8'h03, 0, 0, 0, 0, 8'h00, 8'h01, 0);
check(8'hF6, 8'h03, 5'b10011, 8'hFD, 0, 0, 0, 1, 8'h00, 8'hFF, 0);
check(8'h0A, 8'hFD, 5'b10011, 8'hFD, 0, 0, 0, 1, 8'h00, 8'h01, 0);
check(8'hF6, 8'hFD, 5'b10011, 8'h03, 0, 0, 0, 0, 8'h00, 8'hFF, 0);
check(8'h80, 8'h01, 5'b10011, 8'h80, 0, 0, 0, 1, 8'h00, 8'h00, 0);
check(8'h7F, 8'hFF, 5'b10011, 8'h81, 0, 0, 0, 1, 8'h00, 8'h00, 0);
check(8'h80, 8'hFF, 5'b10011, 8'h80, 0, 0, 1, 1, 8'h00, 8'h00, 0);
check(8'hFB, 8'h00, 5'b10011, 8'h00, 0, 1, 0, 0, 8'h00, 8'h00, 1);
end

for (random_op = 0; random_op < 20; random_op = random_op + 1)
begin
    repeat (100)
    begin
        a = $urandom;
        b = $urandom;
        op = random_op;

        if ((random_op == 11) ||
            (random_op == 12) ||
            (random_op == 13))
        begin
            b = $urandom_range(0, 2*WIDTH);
        end

        if (((random_op == 18) || (random_op == 19)) &&
            ((iteration % 10) == 0))
        begin
            b = 0;
        end

        expected_result = 0;
        expected_carry = 0;
        expected_overflow = 0;
        expected_mul_high = 0;
        expected_div_remainder = 0;
        expected_div_by_zero = 0;

        unsigned_a_ref = a;
        unsigned_b_ref = b;

        signed_a_ref = $signed(a);
        signed_b_ref = $signed(b);

        shift_ref = b;
        rotate_ref = b % WIDTH;

        case (random_op)

            0:
            begin
                unsigned_sum_ref = unsigned_a_ref + unsigned_b_ref;

                expected_result = unsigned_sum_ref;
                expected_carry =
                    (unsigned_sum_ref > ((1 << WIDTH) - 1));

                expected_overflow =
                    (~(a[WIDTH-1] ^ b[WIDTH-1])) &
                    (a[WIDTH-1] ^ expected_result[WIDTH-1]);
            end

            1:
            begin
                expected_result = unsigned_a_ref - unsigned_b_ref;
                expected_carry = (unsigned_a_ref < unsigned_b_ref);

                expected_overflow =
                    (a[WIDTH-1] != b[WIDTH-1]) &&
                    (a[WIDTH-1] != expected_result[WIDTH-1]);
            end

            2:
                expected_result = a & b;

            3:
                expected_result = a | b;

            4:
                expected_result = a ^ b;

            5:
                expected_result = ~a;

            6:
            begin
                expected_result = a + 1'b1;
                expected_carry = (&a);

                expected_overflow =
                    (!a[WIDTH-1]) && expected_result[WIDTH-1];
            end

            7:
            begin
                expected_result = a - 1'b1;
                expected_carry = (a == 0);

                expected_overflow =
                    a[WIDTH-1] && !expected_result[WIDTH-1];
            end

            8:
            begin
                sub_result_ref = a - b;

                expected_result =
                    (signed_a_ref < signed_b_ref) ? 1 : 0;

                expected_carry = (unsigned_a_ref < unsigned_b_ref);

                expected_overflow =
                    (a[WIDTH-1] != b[WIDTH-1]) &&
                    (a[WIDTH-1] != sub_result_ref[WIDTH-1]);
            end

            9:
            begin
                expected_result =
                    (unsigned_a_ref < unsigned_b_ref) ? 1 : 0;

                expected_carry = (unsigned_a_ref < unsigned_b_ref);
            end

            10:
            begin
                expected_result = a - b;
                expected_carry = (unsigned_a_ref < unsigned_b_ref);

                expected_overflow =
                    (a[WIDTH-1] != b[WIDTH-1]) &&
                    (a[WIDTH-1] != expected_result[WIDTH-1]);
            end

            11:
            begin
                if (shift_ref >= WIDTH)
                begin
                    expected_result = 0;
                end
                else if (shift_ref == 0)
                begin
                    expected_result = a;
                end
                else
                begin
                    expected_result = a << shift_ref;
                    expected_carry =
                        (a >> (WIDTH-shift_ref)) & 1;
                end
            end

            12:
            begin
                if (shift_ref >= WIDTH)
                begin
                    expected_result = 0;
                end
                else if (shift_ref == 0)
                begin
                    expected_result = a;
                end
                else
                begin
                    expected_result = a >> shift_ref;
                    expected_carry =
                        (a >> (shift_ref-1)) & 1;
                end
            end

            13:
            begin
                if (shift_ref >= WIDTH)
                begin
                    expected_result =
                        {WIDTH{a[WIDTH-1]}};
                end
                else if (shift_ref == 0)
                begin
                    expected_result = a;
                end
                else
                begin
                    expected_result = signed_a_ref >>> shift_ref;

                    expected_carry =
                        (a >> (shift_ref-1)) & 1;
                end
            end

            14:
            begin
                if (rotate_ref == 0)
                begin
                    expected_result = a;
                end
                else
                begin
                    expected_result =
                        (a << rotate_ref) |
                        (a >> (WIDTH-rotate_ref));

                    expected_carry =
                        (a >> (WIDTH-rotate_ref)) & 1;
                end
            end

            15:
            begin
                if (rotate_ref == 0)
                begin
                    expected_result = a;
                end
                else
                begin
                    expected_result =
                        (a >> rotate_ref) |
                        (a << (WIDTH-rotate_ref));

                    expected_carry =
                        (a >> (rotate_ref-1)) & 1;
                end
            end

            16:
            begin
                expected_product =
                    unsigned_a_ref * unsigned_b_ref;

                expected_result =
                    expected_product[WIDTH-1:0];

                expected_mul_high =
                    expected_product[2*WIDTH-1:WIDTH];

                expected_carry = |expected_mul_high;
                expected_overflow = |expected_mul_high;
            end

            17:
            begin
                signed_product_ref =
                    signed_a_ref * signed_b_ref;

                expected_product = signed_product_ref;

                expected_result =
                    expected_product[WIDTH-1:0];

                expected_mul_high =
                    expected_product[2*WIDTH-1:WIDTH];

                expected_carry =
                    (expected_mul_high !=
                     {WIDTH{expected_result[WIDTH-1]}});

                expected_overflow = expected_carry;
            end

            18:
            begin
                if (b == 0)
                begin
                    expected_result = 0;
                    expected_div_remainder = 0;
                    expected_div_by_zero = 1;
                end
                else
                begin
                    expected_result =
                        unsigned_a_ref / unsigned_b_ref;

                    expected_div_remainder =
                        unsigned_a_ref % unsigned_b_ref;
                end
            end

            19:
            begin
                if (b == 0)
                begin
                    expected_result = 0;
                    expected_div_remainder = 0;
                    expected_div_by_zero = 1;
                end

                else if ((a == {1'b1,{(WIDTH-1){1'b0}}}) &&
                         (b == {WIDTH{1'b1}}))
                begin
                    expected_result = a;
                    expected_div_remainder = 0;
                    expected_overflow = 1;
                end

                else
                begin
                    expected_result =
                        signed_a_ref / signed_b_ref;

                    expected_div_remainder =
                        signed_a_ref % signed_b_ref;
                end
            end

        endcase

        expected_zero = (expected_result == 0);
        expected_negative = expected_result[WIDTH-1];

        #10;

        if ((result !== expected_result) ||
            (carry !== expected_carry) ||
            (overflow !== expected_overflow) ||
            (zero !== expected_zero) ||
            (negative !== expected_negative) ||
            (mul_high !== expected_mul_high) ||
            (div_remainder !== expected_div_remainder) ||
            (div_by_zero !== expected_div_by_zero))
        begin
            $display("\nRANDOM TEST FAILED");
            $display("OPCODE = %b", op);
            $display("A = %h, B = %h", a, b);

            $display(
                "EXPECTED: RESULT=%h CARRY=%b OVERFLOW=%b ZERO=%b NEGATIVE=%b MUL_HIGH=%h DIV_REM=%h DIV_ZERO=%b",
                expected_result,
                expected_carry,
                expected_overflow,
                expected_zero,
                expected_negative,
                expected_mul_high,
                expected_div_remainder,
                expected_div_by_zero
            );

            $display(
                "ACTUAL:   RESULT=%h CARRY=%b OVERFLOW=%b ZERO=%b NEGATIVE=%b MUL_HIGH=%h DIV_REM=%h DIV_ZERO=%b",
                result,
                carry,
                overflow,
                zero,
                negative,
                mul_high,
                div_remainder,
                div_by_zero
            );

            fail_count = fail_count + 1;
        end
        else
        begin
            pass_count = pass_count + 1;
        end

        iteration = iteration + 1;

    end
end

$display("================================\n");
$display("       ALU V2 TEST SUMMARY\n");
$display("================================\n");
$display("Total Tests : %d\n",(pass_count+fail_count));
$display("Passed      : %d\n",pass_count);
$display("Failed      : %d\n",fail_count);
$display("================================");

if (fail_count == 0)
    $display("ALL TESTS PASSED");
else
    $display("SOME TESTS FAILED");


$finish;

end

initial begin
    $dumpfile("alu_v2.vcd");
    $dumpvars(0, alu_v2_tb);
end


endmodule