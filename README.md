## I2C Master-Slave Communication in Verilog
This repository provides a complete Verilog implementation of the I2C (Inter-Integrated Circuit) protocol, featuring both Master and Slave modules. These modules simulate I2C communication in digital systems, ideal for educational and FPGA prototyping purposes.

# Repository Contents
`1`I2C Master.v – Verilog code for the I2C Master module

`2` I2C Slave.v – Verilog code for the I2C Slave module


# Features
`1` I2C Master
* Generates I2C clock (SCL) using configurable divider

* Handles start and stop conditions

* Supports 7-bit addressing

* Supports read and write operations

* Acknowledgment handling (ACK/NACK)

* Tri-state SDA logic control

`2` I2C Slave
* Detects start and stop conditions

* Listens for its address

* Sends and receives 8-bit data

* Sends ACK to master

* Handles both read and write transactions

* Tri-state SDA logic for bus sharing
