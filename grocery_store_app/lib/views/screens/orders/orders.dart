import 'package:flutter/material.dart';
import 'package:grocery_store_app/constants/app_colors.dart';
import 'package:grocery_store_app/views/widgets/header.dart';
import 'package:grocery_store_app/views/widgets/orders_card.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: HeaderWidget(label: 'My Orders')),
      backgroundColor: AppColors.background,
      body: ListView.builder(
        itemCount: 5,
        itemBuilder: (index, context) {
          return OrderCard(
            orderId: 'Order 1',
            date: DateTime.now().toString(),
            itemCount: 2,
            totalAmount: 3,
            status: "Pending",
            onViewDetails: () {},
          );
        },
      ),
    );
  }
}
