`timescale 1ns / 1ps

module top;

reg clk, rst, cancel;
reg [1:0] money;
reg [3:0] sel;

wire [1:0] balance;
wire [1:0] CHOCKLATE_1;
wire [1:0] CHOCKLATE_2;
wire [1:0] CHOCKLATE_3;

Vending_machine dut (
    .clk(clk),
    .rst(rst),
    .cancel(cancel),
    .sel(sel),
    .money(money),
    .balance(balance),
    .CHOCKLATE_1(CHOCKLATE_1),
    .CHOCKLATE_2(CHOCKLATE_2),
    .CHOCKLATE_3(CHOCKLATE_3)
);

// Clock period = 10 ns
initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

initial begin
    rst = 1;
    cancel = 0;
    money = 0;
    sel = 0;

    // ₹5 do aur ₹5 chocolate
    @(negedge clk);
    rst = 0;
    money = 2'b01;
    sel = 1;             // CHOCKLATE_1 = 1

    // ₹10 do aur ₹10 chocolate 
    @(negedge clk);
    money = 2'b10;
    sel = 2;             // CHOCKLATE_2 = 1

    // ₹10 mein ek ₹5 chocolate 
    @(negedge clk);
    money = 2'b10;
    sel = 3;             // CHOCKLATE_1 = 1, balance = 1 (₹5)

    // ₹10 mein do ₹5 chocolates 
    @(negedge clk);
    money = 2'b10;
    sel = 4;             // CHOCKLATE_1 = 2

    // ₹15 mein ek ₹15 chocolate 
    @(negedge clk);
    money = 2'b11;
    sel = 5;             // CHOCKLATE_3 = 1

    // ₹15 mein ₹5 aur ₹10 wali dono chocolates 
    @(negedge clk);
    money = 2'b11;
    sel = 6;             // CHOCKLATE_1 = 1, CHOCKLATE_2 = 1

    @(negedge clk);
    money = 2'b11;
    sel = 7;             // CHOCKLATE_2 = 1, balance = 1 (₹5)

    @(negedge clk);
    money = 2'b11;
    sel = 8;             // CHOCKLATE_1 = 2, balance = 1 (₹5)

    @(negedge clk);
    money = 2'b11;
    sel = 9;             // CHOCKLATE_1 = 3

    @(negedge clk);
    money = 2'b11;
    sel = 10;            // CHOCKLATE_1 = 1, balance = 2 (₹10)

   
    @(negedge clk);
    money = 2'b10;
    sel = 0;            

    
    @(negedge clk);
    money = 0;
    sel = 2;
    cancel = 1;         
    
    @(negedge clk);
    cancel = 0;
    sel = 0;

    @(negedge clk);
    $finish;
end

endmodule