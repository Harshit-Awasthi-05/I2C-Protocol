module i2c slave(
    inout sda,
    inout scl
);

parameter addres_slave = 7'b0000001;
parameter read_address_state = 0;
parameter send_ack_state = 1;
parameter read_data_state = 2;
parameter write_data_state = 3;
parameter send_ack_2_state = 4;

reg [7:0] addr;
reg [7:0] counter;
reg [7:0] state = 0;
reg [7:0] data_in = 0;
reg [7:0] data_out = 0;
reg sda_out = 0;
reg sda_in = 0;
reg wr_enable = 0;
reg start = 0;

assign sda = (wr_enable == 1)? sda_out:1'bz;

always@(negedge sda)
begin
  if(star == 0 && scl == 1)
    begin
      star <= 1;
      counter <= 7;
    end
end

always@(posedge sda)
begin
  if(start == 1 && sca ==1)
    begin
      state <= read_address_state;
      start <= 0;
      wr_enable <= 0;
    end
end

//next state logic

always@(posedge scl)
begin
  if(start == 1)
  begin
    case(state)

        read_address_state:
            begin
              addr[counter] <= sda;
              if(counter == 0)
                state <= send_ack_state;
              else 
                counter <= counter - 1;
            end

        send_ack_state:
            begin
              if(addr[7:1] == addres_slave)
                counter <= 7;
              if(addr[0] == 0)
                state <= read_data_state;
              else 
                state <= write_data_state;
            end
        
        read_data_state:
            begin
              data_in[counter] <= sda;
              if(counter == 0)
              begin
                state <= send_ack_2_state;
              end
              else 
              counter <= counter-1;
            end
        
        send_ack_2_state:
            begin
              state <= read_address_state;
            end

        write_data_state:
            begin
              if(counter ==0)
                state <= read_address_state;
              else 
                counter <= counter - 1;
            end
    endcase
  end
end

//logic output generation

always@(negedge scl)
begin
  case(state)
      read_address_state:
        begin
          wr_enable <= 0;
        end
      
      send_ack_state:
        begin
           sda_out <= 0;
           wr_enable <= 1;
        end

      read_data_state:
        begin
          wr_enable <= 0;
        end
    
      send_ack_2_state:
        begin
          sda_out <= 0;
          wr_enable <= 1;
        end
      
      write_data_state:
        begin
          sda_out <= data_out[counter]
        end
    endcase
end


endmodule