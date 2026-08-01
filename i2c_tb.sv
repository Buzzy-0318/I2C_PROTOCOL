// Code your testbench here
// or browse Examples
`timescale 1ns/1ps

module i2c_tb;

    //----------------------------------------
    // Parameters
    //----------------------------------------

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 7;
    parameter CLOCK_DIV  = 250;

      //----------------------------------------
    // Testbench Signals
    //----------------------------------------

    logic clk;
    logic rst;

    logic start;
    logic rw;

    logic [ADDR_WIDTH-1:0] slave_addr;

    logic [DATA_WIDTH-1:0] tx_data;

    logic [DATA_WIDTH-1:0] rx_data;

    logic busy;
    logic done;
    logic ack_error;

    logic scl;

    tri sda;
  
      //----------------------------------------
    // Slave Model Signals
    //----------------------------------------

    logic sda_drive;

    logic sda_value;
  
  
      //----------------------------------------
    // DUT
    //----------------------------------------

    i2c_master
    #(
        .DATA_WIDTH(DATA_WIDTH),
        .SLAVE_ADDR_WIDTH(ADDR_WIDTH),
        .CLK_DIV(CLOCK_DIV)
    )
    dut
    (
        .clk(clk),
        .rst(rst),

        .start(start),
        .rw(rw),

        .slave_addr(slave_addr),

        .tx_data(tx_data),

        .rx_data(rx_data),

        .busy(busy),
        .done(done),
        .ack_error(ack_error),

        .sda(sda),
        .scl(scl)
    );
  
      //----------------------------------------
    // Clock Generation
    //----------------------------------------

    always #5 clk = ~clk;
  
  
      //----------------------------------------
    // Waveform
    //----------------------------------------

    initial
    begin

        $dumpfile("dump.vcd");

        $dumpvars(0,i2c_tb);

    end
      //----------------------------------------
    // Reset
    //----------------------------------------

    initial
    begin

        clk = 0;

        rst = 1;

        start = 0;

        rw = 0;

        slave_addr = 7'h50;

        tx_data = 8'h00;

        #100;

        rst = 0;

    end
      //----------------------------------------
    // Slave Open Drain Driver
    //----------------------------------------

    assign sda = (sda_drive && (sda_value == 1'b0))
                 ? 1'b0
                 : 1'bz;
  
  initial
begin

    sda_drive = 0;

    sda_value = 1;

end
  
  task automatic send_ack;

begin

    //----------------------------------
    // Wait for ACK Clock
    //----------------------------------

    @(negedge scl);

    sda_drive = 1;
    sda_value = 0;

    @(posedge scl);

    @(negedge scl);

    sda_drive = 0;

end

endtask
  
  task automatic send_nack;

begin

    @(negedge scl);

    sda_drive = 0;

    @(posedge scl);

end

endtask
  
  //--------------------------------------------------
// I2C Write Task
//--------------------------------------------------

task automatic i2c_write
(
    input [6:0] addr,
    input [7:0] data
);

begin

    //------------------------------------------
    // Apply Inputs
    //------------------------------------------

    slave_addr = addr;

    tx_data = data;

    rw = 1'b0;

    //------------------------------------------
    // Start Transaction
    //------------------------------------------

    @(posedge clk);

    start = 1'b1;

    @(posedge clk);

    start = 1'b0;

    //------------------------------------------
    // Address ACK
    //------------------------------------------

    send_ack();

    //------------------------------------------
    // Data ACK
    //------------------------------------------

    send_ack();

    //------------------------------------------
    // Wait for Completion
    //------------------------------------------

    wait(done);

    //------------------------------------------
    // Check Result
    //------------------------------------------

    if(!ack_error)
    begin

        $display("--------------------------------------");
        $display("I2C WRITE PASS");
        $display("Address : %h",addr);
        $display("Data    : %h",data);
        $display("--------------------------------------");

    end

    else
    begin

        $display("--------------------------------------");
        $display("I2C WRITE FAILED");
        $display("ACK ERROR");
        $display("--------------------------------------");

    end

end

endtask
  //--------------------------------------------------
// NACK Test
//--------------------------------------------------

task automatic i2c_write_nack
(
    input [6:0] addr,
    input [7:0] data
);

begin

    slave_addr = addr;

    tx_data = data;

    rw = 0;

    @(posedge clk);

    start = 1;

    @(posedge clk);

    start = 0;

    //----------------------------------
    // Slave rejects Address
    //----------------------------------

    send_nack();

    wait(done);

    if(ack_error)
        $display("PASS : NACK detected.");

    else
        $display("FAIL : NACK not detected.");

end

endtask
  //--------------------------------------------------
// Main Test
//--------------------------------------------------

initial
begin

    //--------------------------------------
    // Wait Reset
    //--------------------------------------

    wait(!rst);

    //--------------------------------------
    // Test 1
    //--------------------------------------

    i2c_write(7'h50,8'hA5);

    //--------------------------------------
    // Test 2
    //--------------------------------------

    i2c_write(7'h50,8'h3C);

    //--------------------------------------
    // Test 3
    //--------------------------------------

    i2c_write(7'h50,8'hFF);

    //--------------------------------------
    // Test 4
    //--------------------------------------

    i2c_write(7'h50,8'h00);

    //--------------------------------------
    // Test 5
    //--------------------------------------

    i2c_write_nack(7'h50,8'hAA);

    //--------------------------------------

    #1000;

    $display("--------------------------------");
    $display("ALL I2C TESTS COMPLETED");
    $display("--------------------------------");

    $finish;

end
endmodule
