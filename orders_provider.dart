// ✅ Firestore for fetching orders
import 'package:cloud_firestore/cloud_firestore.dart';

// ✅ FirebaseAuth to know which user is logged in
import 'package:firebase_auth/firebase_auth.dart';

// ✅ Flutter state management
import 'package:flutter/cupertino.dart';

// ✅ Our order model to structure the order data
import 'package:grocery_app/models/orders_model.dart';

// ✅ Firebase auth instance from your constants file
import 'package:grocery_app/consts/firebase_consts.dart';


// ✅ This provider handles everything related to orders (fetch, update, delete)
class OrdersProvider with ChangeNotifier {
  // 📦 This list holds all orders (one for each item in an order)
  static List<OrderModel> _orders = [];

  // 🔁 Used to prevent fetching orders multiple times at once
  bool _isFetching = false;

  // 🔓 Public getter to access the current orders list
  List<OrderModel> get getOrders {
    return _orders;
  }

  // 🔁 Function to fetch all orders made by the logged-in user
  Future<void> fetchOrders() async {
    // ⛔ If we're already fetching, do nothing
    if (_isFetching) return;

    _isFetching = true;

    // 🔐 Get the currently logged-in user
    final User? user = authInstance.currentUser;

    // ❌ If user is not logged in, clear orders and return
    if (user == null) {
      _orders = [];
      _isFetching = false;
      notifyListeners();
      return;
    }

    try {
      // 📦 Temp list to store new orders
      final List<OrderModel> tempOrders = [];

      // 🔍 Get all orders from Firestore where userId matches current user
      final QuerySnapshot ordersSnapshot = await FirebaseFirestore.instance
          .collection('orders')
          .where('userId', isEqualTo: user.uid)
          .orderBy('orderDate', descending: true)
          .get();

      // 🔄 Loop through each order document
      for (var doc in ordersSnapshot.docs) {
        final orderData = doc.data() as Map<String, dynamic>;

        // 🔍 Basic order info
        final String orderId = orderData['orderId'];
        final Timestamp orderDate = orderData['orderDate'];
        final String status = orderData['status'] ?? 'pending';
        final String userName = orderData['userName'] ?? 'Guest';

        // 🧱 Get the items for this order (each order may contain multiple items)
        final QuerySnapshot itemsSnapshot = await FirebaseFirestore.instance
            .collection('orders')
            .doc(orderId)
            .collection('items')
            .get();

        // ✅ If order has NO items, just show basic order info
        if (itemsSnapshot.docs.isEmpty) {
          tempOrders.add(OrderModel(
            orderId: orderId,
            userId: user.uid,
            productId: '',
            userName: userName,
            price: orderData['totalPrice'] ?? 0.0,
            imageUrl: '',
            quantity: 0,
            orderDate: orderDate,
            status: status,
          ));
        } else {
          // ✅ If order has items, create OrderModel for EACH item
          for (var itemDoc in itemsSnapshot.docs) {
            final itemData = itemDoc.data() as Map<String, dynamic>;

            tempOrders.add(OrderModel(
              orderId: orderId,
              userId: user.uid,
              productId: itemData['productId'] ?? '',
              userName: userName,
              price: itemData['price'] ?? 0.0,
              imageUrl: itemData['imageUrl'] ?? '',
              quantity: itemData['quantity'] ?? 1,
              orderDate: orderDate,
              status: status,
            ));
          }
        }
      }

      // ✅ Update the main orders list with fetched data
      _orders = tempOrders;
    } catch (error) {
      // ❌ If error happens while fetching
      print("Error fetching orders: $error");
    } finally {
      // ✅ Reset the fetch flag and refresh the UI
      _isFetching = false;
      notifyListeners();
    }
  }

  // 🔄 Function to update order status (e.g., pending ➝ shipped)
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      // ✅ Update the order status in Firestore
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({'status': newStatus});

      // 🔄 Also update the order locally in memory
      final orderIndex = _orders.indexWhere((order) => order.orderId == orderId);
      if (orderIndex != -1) {
        final updatedOrder = OrderModel(
          orderId: _orders[orderIndex].orderId,
          userId: _orders[orderIndex].userId,
          productId: _orders[orderIndex].productId,
          userName: _orders[orderIndex].userName,
          price: _orders[orderIndex].price,
          imageUrl: _orders[orderIndex].imageUrl,
          quantity: _orders[orderIndex].quantity,
          orderDate: _orders[orderIndex].orderDate,
          status: newStatus, // ✅ Updated status
        );

        // 🔁 Replace old order with updated one
        _orders.removeAt(orderIndex);
        _orders.insert(orderIndex, updatedOrder);
        notifyListeners(); // 🔔 Refresh UI
      }
    } catch (error) {
      print("Error updating order status: $error");
      rethrow;
    }
  }

  // 🗑️ Function to delete an order from Firestore
  Future<void> deleteOrder(String orderId) async {
    try {
      // ❌ Delete order from Firebase
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .delete();

      // ✅ Remove from local state too
      _orders.removeWhere((order) => order.orderId == orderId);
      notifyListeners();
    } catch (error) {
      print("Error deleting order: $error");
      rethrow;
    }
  }
}
