1. ADDR 
- Bitwidth is 14 bits [13:0]
- MSB [13:13] is used to select between sram and registers (32 bits) (MSB of 1 selects registers)
====Registers:
 [12:10] is used to select between registers
    000 for control [31:0], 
    001 for control [63:32], 
    010 for control [95:64],
    011 for start
    100 for status [31:0], 
    101 for status [63:32], 
    110 for status [95:64],
 ======sram 
 [12:11] is used to select which SRAM
    00 for SRAM A, 
    01 for SRAM B, 
    10 for SRAM C
 [10:2] is the SRAM memory address
 [1:0] selects which of the 32 bits out of the 96 are to be read
    00 for [31:0], 
    01 for [63:32], 
    10 for [95:64]


2. Registers =====================
- We have 97 bits of control, and 96 bits of status

- One control bit is simply called "Start", and is set to 1 to turn on the CGRA

- The other 96 bits of control represent a configuration packet which is input into the shift register of the first PE.
The packets are uploaded 1 at a time, for a total of 36 PE packets and 1 controller packet. 
Once all 37 packets have been uploaded, the CGRA is fully configured
The packets will be "submitted" by pulsing an IO pin once

- Similary. the 96 bits of status represent a similar packet, however it is the output packet from the controller
The IO pin can be pulsed multiple times to instead force the status to be the configuration packet of a PE, if necessary for debugging

3. Memory
- 3 single port SRAMs
- 344 words each
- word width is 96 bits



