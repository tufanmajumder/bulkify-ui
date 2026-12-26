import 'package:flutter_riverpod/flutter_riverpod.dart';

enum OrderStatus { delivered, onProcess, canceled }

class OrderModel {
  final String transactionId;
  final String deliveredTo;
  final String destination;
  final double totalPayment;
  final String date;
  final String dateTimeLabel;
  final OrderStatus status;

  const OrderModel({
    required this.transactionId,
    required this.deliveredTo,
    required this.destination,
    required this.totalPayment,
    required this.date,
    required this.dateTimeLabel,
    required this.status,
  });
}

class OrdersNotifier extends Notifier<List<OrderModel>> {
  @override
  List<OrderModel> build() {
    return const [
      OrderModel(
        transactionId: '#321DERS',
        deliveredTo: 'Home',
        destination: '554 West 142nd Street, New York, NY 10031',
        totalPayment: 12.74,
        date: '06/04/2020',
        dateTimeLabel: '16 June, 11:30AM',
        status: OrderStatus.delivered,
      ),
      OrderModel(
        transactionId: '#321DERS',
        deliveredTo: 'Home',
        destination: '554 West 142nd Street, New York, NY 10031',
        totalPayment: 12.74,
        date: '06/04/2020',
        dateTimeLabel: '16 June, 11:30AM',
        status: OrderStatus.delivered,
      ),
      OrderModel(
        transactionId: '#321DERS',
        deliveredTo: 'Home',
        destination: '554 West 142nd Street, New York, NY 10031',
        totalPayment: 12.74,
        date: '06/04/2020',
        dateTimeLabel: '16 June, 11:30AM',
        status: OrderStatus.delivered,
      ),
      OrderModel(
        transactionId: '#321PDRS',
        deliveredTo: 'Home',
        destination: '554 West 142nd Street, New York, NY 10031',
        totalPayment: 8.52,
        date: '06/04/2020',
        dateTimeLabel: '16 June, 11:30AM',
        status: OrderStatus.onProcess,
      ),
      OrderModel(
        transactionId: '#321DERS',
        deliveredTo: 'Home',
        destination: '554 West 142nd Street, New York, NY 10031',
        totalPayment: 12.74,
        date: '06/04/2020',
        dateTimeLabel: '16 June, 11:30AM',
        status: OrderStatus.canceled,
      ),
    ];
  }

  void addOrder({
    required String transactionId,
    required String deliveredTo,
    required String destination,
    required double totalPayment,
  }) {
    final now = DateTime.now();
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final formattedDate =
        '${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}/${now.year}';
    final hour12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final amPm = now.hour >= 12 ? 'PM' : 'AM';
    final minute = now.minute.toString().padLeft(2, '0');
    final dateTimeLabel =
        '${now.day} ${months[now.month - 1]}, $hour12:$minute$amPm';

    final newOrder = OrderModel(
      transactionId: transactionId,
      deliveredTo: deliveredTo,
      destination: destination,
      totalPayment: totalPayment,
      date: formattedDate,
      dateTimeLabel: dateTimeLabel,
      status: OrderStatus.onProcess,
    );
    state = [newOrder, ...state];
  }
}

final ordersProvider = NotifierProvider<OrdersNotifier, List<OrderModel>>(
  OrdersNotifier.new,
);
