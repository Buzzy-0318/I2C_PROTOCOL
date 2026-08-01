// Code your design here
`timescale 1ns/1ps

module i2c_master #( 
  parameter DATA_WIDTH = 8,
  parameter SLAVE_ADDR_WIDTH = 7,
  parameter CLK_DIV = 250) (
    
      input logic clk,
  input logic rst,
  input logic start,
  input logic rw,
  input logic [SLAVE_ADDR_WIDTH -1 :0] slave_addr,
  input logic [DATA_WIDTH -1 :0] tx_data,
  
  output logic [DATA_WIDTH -1:0] rx_data,
  output logic busy,
  output logic done,
  output logic ack_error,
  
  
  output logic scl,
  inout wire sda
 );
  
  logic [DATA_WIDTH-1 : 0] tx_shift_reg; 
  
  logic [DATA_WIDTH-1 :0] shift_reg;
  logic [DATA_WIDTH-1 : 0] rx_shift_reg;
  
  logic sda_out;
  logic sda_oe;
  logic sda_in;
  
  logic busy_reg;
  logic done_reg;
  logic ack_error_reg;
  logic scl_reg;
  
  logic [3:0] bit_count;

  logic [SLAVE_ADDR_WIDTH:0] address_reg;

logic shift_address;
  
  
  typedef enum logic [2:0] {
    IDLE,
    START,
    ADDRESS,
    ADDRESS_ACK,
    DATA,
    DATA_ACK,
    STOP,
    DONE
} state_t;
  
  
  state_t state,next_state;
  ///next stage
  always_ff @(posedge clk )
    begin
      if(rst)
        state <= IDLE;
      else
        begin
          state <= next_state;
        end
    end
  
  
  //next state   
  always_comb 
    begin
      next_state = state;
      case(state)
        
          
          IDLE : begin 
                   
            if(start)
              next_state = START;
          end
          
          
          START : begin
            
            next_state = ADDRESS;
          end
          
          ADDRESS : begin
            if(bit_count==8)
              begin
                next_state = ADDRESS_ACK;
              end
          end
          
          ADDRESS_ACK : begin
            if(sda_in == 1'b0)
              begin
                if(rw)
begin
    next_state = DATA;
end
else
begin
    next_state = DATA;
end
              end
            else
              begin
                next_state = STOP;
              end
          end
          
          DATA : begin
            if(bit_count == 8)
              begin
                next_state = DATA_ACK;
              end
          end
          
          
          DATA_ACK : begin
            if(sda_in == 1'b0)
              begin
                next_state = STOP;
              end
            else 
              next_state = STOP;
            
          end
          
          STOP : begin
            next_state = DONE;
          end
          
          DONE : begin
             next_state = IDLE ;
          end
          
          default : 
          next_state = IDLE;
          
          
        
          endcase
    end
          
  /// datatpath

logic shift_data;


  
//--------------------------------------------------
// Controller Signals
//--------------------------------------------------

logic load_address;

logic load_tx;

logic shift_tx;

logic shift_rx;

logic clear_counter;

logic increment_counter;

logic generate_start;

logic generate_stop;

logic sample_ack;
      
  
 always_comb
begin

    //--------------------------------
    // Defaults
    //--------------------------------

    load_address      = 0;
    load_tx           = 0;
    shift_tx          = 0;
    shift_rx          = 0;

    clear_counter     = 0;
    increment_counter = 0;

    generate_start    = 0;
    generate_stop     = 0;

    sample_ack        = 0;

    busy_reg          = 0;
    done_reg          = 0;

    case(state)
      
        IDLE:
begin

    busy_reg = 0;

end
        
        START:
begin

    busy_reg = 1;

    generate_start = 1;

    load_address = 1;

    clear_counter = 1;

end
      ADDRESS:
begin

    busy_reg = 1;

    shift_tx = 1;

    increment_counter = 1;

end
        ADDRESS_ACK:
begin

    busy_reg = 1;

    sample_ack = 1;

end
        
        DATA:
begin

    busy_reg = 1;

    shift_tx = 1;

    shift_rx = 1;

    increment_counter = 1;

end
        
        DATA_ACK:
begin

    busy_reg = 1;

    sample_ack = 1;

end
        
        
        STOP:
begin

    busy_reg = 1;

    generate_stop = 1;

end
        DONE:
begin

    done_reg = 1;

end
        
     
          endcase

end
      

  //--------------------------------------------------
// Datapath
//--------------------------------------------------

always_ff @(posedge clk or posedge rst)
begin

    if(rst)
    begin

        address_reg   <= '0;
        tx_shift_reg  <= '0;
        rx_shift_reg  <= '0;
        rx_data       <= '0;

        bit_count     <= '0;

        sda_out       <= 1'b1;
        sda_oe        <= 1'b0;

        busy_reg      <= 1'b0;
        done_reg      <= 1'b0;
        ack_error_reg <= 1'b0;

    end

    else
    begin

        //--------------------------------------
        // Default Outputs
        //--------------------------------------

        done_reg <= 1'b0;

        busy_reg <= (state != IDLE);

        //--------------------------------------
        // Load Address
        //--------------------------------------

        if(load_address)
        begin

            address_reg <= {slave_addr,rw};

            bit_count <= 0;

        end

        //--------------------------------------
        // Shift Address
        //--------------------------------------

        if(shift_address)
        begin

            sda_oe  <= 1'b1;

          sda_out <= address_reg[SLAVE_ADDR_WIDTH];

            address_reg <=
          {address_reg[SLAVE_ADDR_WIDTH-1:0],1'b0};

            bit_count <= bit_count + 1;

        end

        //--------------------------------------
        // Load TX Data
        //--------------------------------------

        if(load_tx)
        begin

            tx_shift_reg <= tx_data;

            bit_count <= 0;

        end

        //--------------------------------------
        // Shift TX Data
        //--------------------------------------

        if(shift_data)
        begin

            sda_oe <= 1'b1;

            sda_out <= tx_shift_reg[DATA_WIDTH-1];

            tx_shift_reg <=
            {tx_shift_reg[DATA_WIDTH-2:0],1'b0};

            bit_count <= bit_count + 1;

        end

        //--------------------------------------
        // Shift RX Data
        //--------------------------------------

        if(shift_rx)
        begin

            rx_shift_reg <=
            {rx_shift_reg[DATA_WIDTH-2:0],sda_in};

            bit_count <= bit_count + 1;

        end

        //--------------------------------------
        // Generate START
        //--------------------------------------

        if(generate_start)
        begin

            sda_oe  <= 1'b1;

            sda_out <= 1'b0;

        end

        //--------------------------------------
        // Generate STOP
        //--------------------------------------

        if(generate_stop)
        begin

            sda_oe  <= 1'b1;

            sda_out <= 1'b1;

        end

        //--------------------------------------
        // ACK Sampling
        //--------------------------------------

        if(sample_ack)
        begin

            sda_oe <= 1'b0;

            if(sda_in)
                ack_error_reg <= 1'b1;
            else
                ack_error_reg <= 1'b0;

        end

        //--------------------------------------
        // Store Read Data
        //--------------------------------------

        if(state==DONE)
        begin

            rx_data <= rx_shift_reg;

            done_reg <= 1'b1;

        end

    end

end
  
  //--------------------------------------------------
// Outputs
//--------------------------------------------------

assign scl = scl_reg;

assign busy = busy_reg;

assign done = done_reg;

assign ack_error = ack_error_reg;

assign sda = (sda_oe) ? sda_out : 1'bz;

assign sda_in = sda;
  
  endmodule
      
      
      
      
      
      
      
      
      