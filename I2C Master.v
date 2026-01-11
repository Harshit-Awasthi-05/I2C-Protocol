module master(
    input clk,
    input rst, // reset value
    input [6:0]addrs_top,
    input [7:0]data_in_top,
    input enable,
    input rd_wr, // given by top module // read write value given by master

    output reg[7:0] data_out,
    output wire ready,

    inout sda,
    inout scl,
);

parameter idle_state = 0;
parameter start_state = 1;
parameter adress_state =2; 
parameter read_ack_state = 3;
parameter write_data_state = 4;
parameter write_ack_state = 5;
parameter read_data_state = 6;
parameter read_ack_2_state = 7;
parameter stop_state = 7;
parameter div_const = 4;

reg[7:0] state;
reg[7:0] temp_addr;
reg[7:0] temp_data;
reg[7:0] counter1=0;
reg[7:0] counter2=0;
reg wr_enable;
reg sda_out;
reg i2c_clk;
reg i2c_scl_enable=0;

//logic for clock generation 

always@(posedge clk)
begin

  if(counter1 == (div_const/2)-1)
  begin
    i2c_clk = ~i2c_clk;
    counter1 = 0;
  end

  else
    counter1 = counter1+1;  

end

assign scl = (i2c_scl_enable == 0)?1:i2c_clk;

// logic i2c scl enable

always@(posedge i2c_clk, posedge rst)
begin

    if(rst == 1)
        i2c_scl_enable <=0;
    else if(state == idle_state || state == start_state || state == stop_state)
        i2c_scl_enable = 0;
    else 
        i2c_scl_enable <= 1;
        
end 

// state maschine logic 

always@ (posedge i2c_clk, posedge rst)
begin
  case(state)
    idle_state:
        begin
          if(enable)
            begin
              state<=start_state;
              temp_addr = {addrs_top,rd_wr};
              temp_data = data_in_top;
            end
          else
            state <= idle_state;  
        end

    start_state:
        begin
          counter2 <=7;
          state <= adress_state;
        end

    address_state:
        begin
          if(counter == 0 )
            state <= read_ack_state;
          else
            counter2 = counter2 - 1;
        end

     read_ack_state:
            begin
              if(sda == 0)
                begin
                  counter2<=7;

                  if(temp_addr[0] == 0)
                    state <= write_data_state;

                  else 
                    state <= read_data_state;  
                end

              else 
                state <= stop_state;   
            end

     write_data_state:
      begin
        if(counter2 == 0)
          state <= read_ack_2_state;
        else 
          counter2 <= counter2-1;
      end

     read_ack_2_state:
      begin
        if(sda == 0 && enable == 1)
          begin
            state <= idle_state;
          end
        else 
          state <= stop_state;  
      end
     
     read_data_state:
      begin
        data_out[counter2] <= sda;
        if(counter2 == 0)
          state <= write_ack_state;
        else 
          counter2 <= counter2-1;
      end

     write_ack_state:
      begin
        state <= stop_state;
      end

     stop_state:
      begin
        state <= idle_state;
      end
    endcase
end

// logic for generating output 

always@ (negedge i2c_clk , posedge rst)
begin
  if(rst == 1)
    begin
      wr_enable <= 1;
      sda_out<= 1;
    end

  else 
    begin
      case(state)
        start_state : 
            begin
              wr_enable <=1;
              sda_out <=0;
            end

        address_state : 
            begin
              sda_out <= temp_addr[counter2];
            end
        
        read_ack_state: 
          begin
            wr_enable <= 0 ;
          end

        write_data_state:
          begin
            wr_enable <=1;
            sda_out <= temp_data[counter2];
          end

        read_data_state:
          begin
            wr_enable <= 0;
          end

        write_ack_state:
          begin
            wr_enable <= 1 ;
            sda_out <= 0;
          end

        stop_state:
          begin
            wr_enable <= 1;
            sda_out <= 1;
          end
        endcase
    end  
end 

// logic for SDA 

assign sda = (wr_enable == 1)? sda_out : 1'bz;

// logic for ready

assign ready = (rst == 0  && state == idle_state)? 1 : 0;


endmodule 