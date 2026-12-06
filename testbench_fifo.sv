`timescale 1ns / 1ps
module testbench_fifo;
localparam int unsigned FIFO_WIDTH = 8;
localparam int unsigned FIFO_DEPTH = 8;
logic clk;
logic n_rst;
logic[(FIFO_WIDTH)-1:0] DATA_IN;
logic wr_buffer;
logic rd_buffer;
logic flag_empty;
logic flag_full;
logic[(FIFO_WIDTH)-1:0] DATA_OUT;
logic[$clog2(FIFO_DEPTH)-1:0] rd_ptr_previous;

syncFIFO dut(.clk(clk),.n_rst(n_rst),.DATA_IN(DATA_IN),.wr_buffer(wr_buffer),.rd_buffer(rd_buffer),.flag_empty(flag_empty),.flag_full(flag_full),.DATA_OUT(DATA_OUT));

//Generate a clock every 10ns
always #10 begin
clk = ~clk;
end

initial begin
//Reset FIFO
clk = 1'b0;
n_rst = 1'b0;
DATA_IN = '0;
wr_buffer = 1'b0;
rd_buffer = 1'b0;

//Release reset
#25;
n_rst = 1'b1;

//Sequential data write and read access
wr_buffer = 1'b1;
for(int i = 128; i<136; i++) begin
    DATA_IN = i;
    @(posedge clk); //Data is written 
    #1;
    rd_buffer = 1'b1;
    rd_ptr_previous = dut.rd_ptr;
    @(posedge clk) //Data is read
    #1;
    if(DATA_OUT == i) 
        $display("(Time : %0t) Read PASS for entry %0d",$time,dut.rd_ptr);
    else
        $display("(Time : %0t) Read FAIL for entry %0d  ( Expected %0d but read %0d ) ",$time, dut.rd_ptr,dut.memory[rd_ptr_previous],DATA_OUT);
    #10;
end
$display("(Time : %0t) Sequential data write and read test cases performed.",$time);
#10;
wr_buffer = 1'b0;
rd_buffer = 1'b0;
#10;

//Filling the FIFO
wr_buffer = 1'b1;
for(int i = 128; i < 135; i++) begin
    DATA_IN = i;
    @(posedge clk);
    #1; 
end
#10;
if(flag_full) 
    $display("(Time : %0t) FIFO is full.",$time);
else
    $display("(Time : %0t) FIFO is not full.",$time);

#10;    
//Writing into FIFO after it has been filled
DATA_IN = 8'd255;
@(posedge clk);
#1;
if(dut.wr_ptr == 7)
    $display("(Time : %0t) FIFO blocked write access. when FULL.",$time);
else
    $display("(Time : %0t) Write was still performed when FULL",$time);
#10;
wr_buffer = 1'b0;
//Read all entries from FIFO and check empty flag
rd_buffer = 1'b1;
for(int k = 0; k<7; k++) begin
    @(posedge clk);
    #1;
end

if(flag_empty) 
    $display("(Time : %0t) FIFO is empty.",$time);
else
    $display("(Time : %0t) FAIL : FIFO is not empty:",$time);
#20;
$finish;
end
endmodule



