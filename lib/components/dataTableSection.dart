import 'package:flutter/material.dart';

class Transaction {
  final String accountNo;
  final String trxNo;
  final String time;
  final String recipient;
  final String receiverAccount;
  final String bank;
  final String amount;
  final String charge;
  final String paidAmount;
  final String status;

  const Transaction({
    required this.accountNo,
    required this.trxNo,
    required this.time,
    required this.recipient,
    required this.receiverAccount,
    required this.bank,
    required this.amount,
    required this.charge,
    required this.paidAmount,
    required this.status,
  });
}

class DataTableSection extends StatelessWidget {
  final List<Transaction> transactions;

  const DataTableSection({
    super.key,
    this.transactions = const [
      // Example transaction data
      Transaction(
        accountNo: "accountNo",
        trxNo: "trxNo",
        time: "time",
        recipient: "recipient",
        receiverAccount: "receiverAccount",
        bank: "bank",
        amount: "amount",
        charge: "charge",
        paidAmount: "paidAmount",
        status: "status",
      ),
      Transaction(
        accountNo: "accountNo",
        trxNo: "trxNo",
        time: "time",
        recipient: "recipient",
        receiverAccount: "receiverAccount",
        bank: "bank",
        amount: "amount",
        charge: "charge",
        paidAmount: "paidAmount",
        status: "status",
      ),
    ],
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    final headers = [
      'Account No.',
      'TRX No.',
      'Time',
      'Recipient',
      'Receiver Account No.',
      'Bank',
      'Amount',
      'Charge',
      'Paid Amount',
      'Status',
    ];

    if (isMobile) {
      // Mobile: Card-based layout
      return Column(
        children: [
          // Header for mobile
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: const BoxDecoration(
              color: Color(0xFF14233D),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: const Text(
              'Transfer History',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          // Transaction cards for mobile
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
            ),
            child: transactions.isEmpty
                ? Container(
                    padding: const EdgeInsets.all(20),
                    child: const Text(
                      'No transactions found',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                : Column(
                    children: transactions
                        .map(
                          (transaction) => _buildTransactionCard(
                            accountNo: transaction.accountNo,
                            trxNo: transaction.trxNo,
                            time: transaction.time,
                            recipient: transaction.recipient,
                            receiverAccount: transaction.receiverAccount,
                            bank: transaction.bank,
                            amount: transaction.amount,
                            charge: transaction.charge,
                            paidAmount: transaction.paidAmount,
                            status: transaction.status,
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      );
    }

    // Desktop: Table layout
    return Column(
      children: [
        // Header row
        Container(
          decoration: const BoxDecoration(
            color: Color(0xFF14233D),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: headers
                  .map(
                    (header) => Container(
                      width: 120, // Fixed width for each column
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 8,
                      ),
                      child: Text(
                        header,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        // Data rows
        Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
          ),
          child: transactions.isEmpty
              ? Container(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: const Center(
                    child: Text(
                      'No transactions found',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ),
                )
              : Column(
                  children: transactions
                      .map(
                        (transaction) => Container(
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: Colors.grey.shade200),
                            ),
                          ),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _buildTableCell(transaction.accountNo),
                                _buildTableCell(transaction.trxNo),
                                _buildTableCell(transaction.time),
                                _buildTableCell(transaction.recipient),
                                _buildTableCell(transaction.receiverAccount),
                                _buildTableCell(transaction.bank),
                                _buildTableCell(transaction.amount),
                                _buildTableCell(transaction.charge),
                                _buildTableCell(transaction.paidAmount),
                                _buildStatusCell(transaction.status),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildTableCell(String text) {
    return Container(
      width: 120,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: Color(0xFF14233D)),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildStatusCell(String status) {
    return Container(
      width: 120,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: status == 'Completed'
              ? Colors.green.shade100
              : Colors.orange.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          status,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: status == 'Completed'
                ? Colors.green.shade800
                : Colors.orange.shade800,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildTransactionCard({
    required String accountNo,
    required String trxNo,
    required String time,
    required String recipient,
    required String receiverAccount,
    required String bank,
    required String amount,
    required String charge,
    required String paidAmount,
    required String status,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Transaction header with TRX No and status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  trxNo,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF14233D),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: status == 'Completed'
                      ? Colors.green.shade100
                      : Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: status == 'Completed'
                        ? Colors.green.shade800
                        : Colors.orange.shade800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Transaction details
          _buildDetailRow('Time', time),
          _buildDetailRow('Recipient', recipient),
          _buildDetailRow('Account No.', accountNo),
          _buildDetailRow('Receiver Account', receiverAccount),
          _buildDetailRow('Bank', bank),

          const Divider(height: 20),

          // Amount section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Amount',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  Text(
                    amount,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14233D),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Charge',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  Text(
                    charge,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Total Paid',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  Text(
                    paidAmount,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.lightBlue,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF14233D),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
