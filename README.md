# Chocklate-Vending-machine
Chocolate Vending Machine in Verilog
A synchronous finite state machine (FSM) accepts a payment of ₹5, ₹10 or ₹15, dispenses the selected chocolate combination and returns change. For example, a customer who pays ₹10 and chooses one ₹5 chocolate receives one chocolate and ₹5 back. Cancelling that order returns the full ₹10.
Interface
Port	Direction	Width	Meaning
clk	Input	1	Rising-edge clock
rst	Input	1	Active-high synchronous reset. Clears the stored payment and outputs.
money	Input	2	0 = no payment, 1 = ₹5, 2 = ₹10, 3 = ₹15
sel	Input	4	Purchase option from the table below. Zero means wait.
cancel	Input	1	Request a full refund
CHOCKLATE_1	Output	2	Quantity of ₹5 chocolates dispensed
CHOCKLATE_2	Output	2	Quantity of ₹10 chocolates dispensed
CHOCKLATE_3	Output	2	Quantity of ₹15 chocolates dispensed
balance	Output	2	Change or refund in units of ₹5. For example, 2'b10 means ₹10 returned.


Purchase options
The selection code belongs to a specific payment amount. For example, one ₹5 chocolate uses selection 1 after a ₹5 payment and selection 3 after a ₹10 payment.
Payment	Selection (decimal)	Chocolates dispensed	Change
₹5	1	One ₹5 chocolate	₹0
₹10	2	One ₹10 chocolate	₹0
₹10	3	One ₹5 chocolate	₹5
₹10	4	Two ₹5 chocolates	₹0
₹15	5	One ₹15 chocolate	₹0
₹15	6	One ₹5 chocolate and one ₹10 chocolate	₹0
₹15	7	One ₹10 chocolate	₹5
₹15	8	Two ₹5 chocolates	₹5
₹15	9	Three ₹5 chocolates	₹0
₹15	10	One ₹5 chocolate	₹10


How the FSM works
The state register pstate records the payment: A = idle, B = ₹5, C = ₹10 and D = ₹15.
- Accept payment. In state A, combinational logic decodes money into available_amount. A customer can pay and select a valid option on the same rising edge. A stored payment is held until purchase, cancellation or reset; additional payments do not accumulate.
- Wait. With no selection or an option outside the current payment menu, the FSM retains the amount and drives the transaction outputs to zero.
- Dispense. A valid selection sets the chocolate quantities and change on the rising edge and returns the FSM to A. The registered outputs describe that clock cycle. Consecutive cycles can carry separate orders.
- Handle simultaneous requests. Reset has highest priority. Otherwise, cancellation takes priority over selection and returns the available amount with all chocolate quantities at zero.
Simulate in Vivado
1. Add Vending_machine.v under Design Sources. The design module is Vending_machine.
2. Add Vending_machine_tb.v under Simulation Sources. Set top as the simulation top module.
3. Select Run Simulation → Run Behavioral Simulation, then Run All.
4. Display clk, rst, money, sel, cancel, the three chocolate outputs and balance. Add dut.pstate to see when a payment is retained.
What to check
The testbench uses a 10 ns clock. It changes inputs on falling edges so they are stable before the controller samples them on rising edges. It drives all ten purchase options, then stores ₹10 and requests cancellation and a purchase together. Check the registered outputs just after each indicated rising edge.
Rising edge	Stimulus	Expected result
5 ns	Reset asserted	State A; quantities and balance all zero
35 ns	Pay ₹10 and select one ₹5 chocolate	CHOCKLATE_1 = 1, balance = 1 (₹5 change), state A
115 ns	Pay ₹10 with no selection	State C; quantities and balance all zero
125 ns	Select a ₹10 chocolate and assert cancel	balance = 2 (₹10 refund), all quantities zero, state A


These are expected waveform values derived from the RTL and stimulus. The testbench ends with $finish and uses waveform inspection for verification.
RTL concepts demonstrated
- State encoding to remember the amount between clock edges.
- Combinational decoding and clocked logic to translate payment and selection into registered transaction outputs.
- Priority logic to resolve reset, cancellation and purchase requests.
- Directed testing of exact payment, change, multiple chocolates, delayed selection and cancellation.
