//APB Protocol - non pipelined and sync protocol
//Each trabnsfer takes 2 cycles to complete
//to access programmanble control registers of peripheral devices - connected to the main memory system using APB bridge (APB <-> AXI)
//APB bridge initiates the transfers - it can be referred as a requester as well

module apb_master (
    input  logic         pclk,
    input  logic         presetn,

    // Master -> APB bus (driven by master)
    output logic [31:0]   paddr,
    output logic          pwrite,
    output logic [31:0]   pwdata,
    output logic [2:0]    pprot,     // APB4: 3 bits (often [2:0])
    output logic          pselA,
    output logic          pselB,
    output logic          penable,
    output logic [3:0]    pstrb,     // APB4: usually DATA_W/8 (32-bit => 4)

    // APB bus -> Master (returned by slave/interconnect)
    input  logic [31:0]   prdata,
    input  logic          pready,
    input  logic          pslverr
);

    logic pending;

    typedef enum logic [1:0] {IDLE = 2'b00, SETUP = 2'b01, ACCESS = 2'b10;} apb_state;

    apb_state current_state, next_state;


    always@(posedge pclk) begin
        if(!presetn) begin
            current_state <= IDLE;
        end else begin
            current_state <= next_state;
        end
    end

        
    always_comb begin
        case(current_state):
            IDLE:   next_state = pending ? SETUP : IDLE;
            SETUP:  next_state = ACCESS;
            ACCESS: (pready ? (pending ? SETUP : IDLE) : ACCESS);
            default: next_state = IDLE;    
        endcase
    end

    always_comb begin
        
    end


endmodule