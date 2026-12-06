`timescale 1ns / 1ps

module syncFIFO#(parameter int unsigned FIFO_WIDTH = 8,
                 parameter int unsigned FIFO_DEPTH = 8)(
    input logic clk,
    input logic n_rst,
    input logic[(FIFO_WIDTH)-1:0] DATA_IN,
    input logic wr_buffer,
    input logic rd_buffer,
    output logic flag_empty,
    output logic flag_full,
    output logic[(FIFO_WIDTH)-1:0] DATA_OUT
);

logic[(FIFO_WIDTH-1):0] memory[(FIFO_DEPTH)-1:0];
logic[$clog2(FIFO_DEPTH)-1:0] wr_ptr;
logic[$clog2(FIFO_DEPTH)-1:0] rd_ptr;
logic[$clog2(FIFO_DEPTH)-1:0] wr_ptr_next;
logic[$clog2(FIFO_DEPTH)-1:0] rd_ptr_next;

//Write into FIFO or read from FIFO at every positive edge of clock
always_ff @(posedge clk or negedge n_rst) begin
    if(!n_rst) begin
        for(int i = 0; i < FIFO_DEPTH; i++) begin
            memory[i] <= '0;
        end            
        DATA_OUT <= '0;
    end else begin
    
        if(!flag_full && wr_buffer) begin
            memory[wr_ptr] <= DATA_IN;
        end 
        
        if(!flag_empty && rd_buffer) begin
            DATA_OUT <= memory[rd_ptr];
        end
    end
end

//Handling pointers
logic wr_valid; 
logic rd_valid; 

assign wr_valid = (wr_buffer && !flag_full);
assign rd_valid = (rd_buffer && !flag_empty);


always_comb begin
    wr_ptr_next = wr_ptr;
    rd_ptr_next = rd_ptr;
    case({wr_valid,rd_valid}) 
        2'b10 :
            wr_ptr_next = wr_ptr + 1'b1;
        2'b01:
            rd_ptr_next = rd_ptr + 1'b1;
        2'b11 : begin
            wr_ptr_next = wr_ptr + 1'b1;
            rd_ptr_next = rd_ptr + 1'b1;
        end
     endcase
end
    
always_ff @(posedge clk or negedge n_rst) begin
    if(!n_rst) begin
        wr_ptr <= '0;
        rd_ptr <= '0;
    end else begin
        wr_ptr <= wr_ptr_next;
        rd_ptr <= rd_ptr_next;
   end
end

//Handling flags
always_ff @(posedge clk or negedge n_rst) begin
    if(!n_rst) begin
        flag_empty <= 1'b1;
        flag_full <= 1'b0;
    end else begin
        if(wr_ptr_next + 1'b1 == rd_ptr_next)  begin
            flag_full <= 1'b1;
            flag_empty <= 1'b0;
        end else if(wr_ptr_next == rd_ptr_next) begin
            flag_empty <= 1'b1;
            flag_full <= 1'b0;
        end else begin
            flag_empty <= 1'b0;
            flag_full <= 1'b0;
        end
   end
end
endmodule

