import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/order_model.dart';
import '../features/home/models/cart_model.dart';
import '../core/utils/secure_logger.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // final FirebaseAuth _auth = FirebaseAuth.instance; // Unused for now

  // Get current user ID from SharedPreferences
  Future<String> get currentUserId async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_Id');
    
    if (userId == null || userId.isEmpty) {
      throw Exception('User not logged in - user_Id not found in SharedPreferences');
    }
    
    return userId;
  }


  Future<String> getOrderLength() async{
    final snapshot = await _firestore.collection('orders').get();
    final len = (snapshot.docs.length+1).toString();
    return "ORD_$len";
  }
  // Add this method to FirebaseService class:
Future<OrderModel?> getOrderByPaymentId(String paymentId) async {
  try {
    final snapshot = await _firestore.collection('orders')
        .where('payment_id', isEqualTo: paymentId)
        .limit(1)
        .get();
    
    if (snapshot.docs.isNotEmpty) {
      return OrderModel.fromMap(snapshot.docs.first.data());
    }
    
    return null;
  } catch (e) {
    SecureLogger.error('Error getting order by payment ID', e);
    return null;
  }
}

// Update the createOrder method to return the actual order ID:
// firebase_service.dart - Fix createOrder method
Future<String> createOrder({
  required List<CartItem> cartItems,
  required double totalAmount,
  required String userId,
  required String paymentId,
  required int quantity,
}) async {
  try {
    SharedPreferences pref = await SharedPreferences.getInstance();
    final orderId = await getOrderLength();
    final userName = pref.getString("userName") ?? "Guest";
    
    // ✅ DEBUG: Log the user ID being used
    print("🆔 Creating order with user_id: $userId");
    print("🆔 Order ID: $orderId");
    print("🆔 Payment ID: $paymentId");

    final orderItems = cartItems
        .map((cartItem) => OrderItem.fromCartItem(cartItem))
        .toList();

    final qrCodeData = _generateQRCodeData(orderId, totalAmount);

    // ✅ Create order document with explicit field mapping
    final orderData = {
      'order_id': orderId,
      'user_id': userId, // ✅ CRITICAL: Ensure this matches getUserOrders filter
      'user_name': userName,
      'items': orderItems.map((item) => item.toMap()).toList(),
      'total_amount': totalAmount,
      'quantity': quantity,
      'payment_id': paymentId,
      'status': 'pending', // ✅ Make sure this matches OrderStatus.pending
      'created_at': FieldValue.serverTimestamp(),
      'served_time': null,
      'qr_code_data': qrCodeData,
    };

    print("📝 Creating order with data: $orderData"); // ✅ DEBUG LOG

    await FirebaseFirestore.instance.collection('orders').add(orderData);
    
    print("✅ Order created successfully in Firebase"); // ✅ DEBUG LOG
    
    return orderId;
  } catch (e) {
    print("❌ Error creating order: $e"); // ✅ DEBUG LOG
    SecureLogger.error('Error creating order in Firebase', e);
    throw Exception('Failed to create order');
  }
}


  Future<void> createpayment(String paymentId, String orderId, double totalAmount) async{
    try{
      await FirebaseFirestore.instance.collection("payment").add({
        'payment_id':paymentId,
        'order_id':orderId,
        'amount':totalAmount,
        'time': FieldValue.serverTimestamp(),
      });
    }catch(e){
      SecureLogger.error('Error creating payment', e);
    }
  }

  // Generate QR code data with order details
  String _generateQRCodeData(String orderId, double totalAmount) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'CAFEAURA|$orderId|${totalAmount.toStringAsFixed(2)}|$timestamp';
  }

  // Update order status
  // Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
  //   try {
  //     await _firestore.collection('order').doc(orderId).update({
  //       'status': status.toString().split('.').last,
  //       'served_time': FieldValue.serverTimestamp(),
  //     });
  //   } catch (e) {
  //     SecureLogger.error('Error updating order status', e);
  //   }
  // }

  // Get all orders for current user - returns a broadcast stream to allow multiple listeners
  // firebase_service.dart - Add debugging to getUserOrders
// REPLACE getUserOrders() method in firebase_service.dart
Stream<List<OrderModel>> getUserOrders() {
  return Stream.fromFuture(currentUserId).asyncExpand<List<OrderModel>>((userId) {
    try {
      print("🔍 Getting orders for user ID: $userId");
      
      return _firestore
          .collection('orders')
          .where('user_id', isEqualTo: userId)
          // ✅ REMOVED .orderBy() to avoid index requirement
          .snapshots()
          .map<List<OrderModel>>((snapshot) {
        
        print("📊 Found ${snapshot.docs.length} orders in Firebase");
        
        List<OrderModel> orders = snapshot.docs
            .map((doc) {
              try {
                final orderData = doc.data();
                print("📄 Order data: ${orderData['order_id']} - Status: ${orderData['status']}");
                return OrderModel.fromMap(orderData);
              } catch (e) {
                print('Error parsing order document: ${doc.id} - Error: $e');
                return null;
              }
            })
            .where((order) => order != null)
            .cast<OrderModel>()
            .toList();

        // ✅ SORT IN DART INSTEAD OF FIREBASE
        orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        print("✅ Successfully parsed ${orders.length} orders");
        return orders;
      });
    } catch (e) {
      print('❌ Error in getUserOrders stream: $e');
      return Stream<List<OrderModel>>.error(e);
    }
  }).asBroadcastStream();
}



  // Get single order by ID
 // firebase_service.dart - Fix getOrderById method
Future<OrderModel?> getOrderById(String orderId) async {
  try {
    print("🔍 Searching for order with ID: $orderId");
    
    // Search by order_id field
    final snapshot = await _firestore.collection('orders')
        .where('order_id', isEqualTo: orderId)
        .limit(1)
        .get();
    
    if (snapshot.docs.isNotEmpty) {
      print("✅ Found order by order_id: $orderId");
      return OrderModel.fromMap(snapshot.docs.first.data());
    }
    
    // If not found by order_id, try searching by payment_id as fallback
    final paymentSnapshot = await _firestore.collection('orders')
        .where('payment_id', isEqualTo: orderId)
        .limit(1)
        .get();
    
    if (paymentSnapshot.docs.isNotEmpty) {
      print("✅ Found order by payment_id: $orderId");
      return OrderModel.fromMap(paymentSnapshot.docs.first.data());
    }
    
    print("❌ Order not found for ID: $orderId");
    return null;
  } catch (e) {
    print("❌ Error getting order by ID: $e");
    return null;
  }
}

// firebase_service.dart - ADD THIS METHOD
Future<void> debugUserIdStatus() async {
  try {
    String userId = await currentUserId;
    print("🔍 Current stored user_Id: '$userId'");
    
    // Check if it's the problematic "-"
    if (userId == "-" || userId.isEmpty) {
      print("❌ Invalid user_Id detected! This is why orders don't show.");
      
      // Fix it automatically
      SharedPreferences pref = await SharedPreferences.getInstance();
      String newUserId = "user_${DateTime.now().millisecondsSinceEpoch}";
      await pref.setString("user_Id", newUserId);
      print("✅ Fixed user_Id to: $newUserId");
    }
  } catch (e) {
    print("❌ Error checking user_Id: $e");
  }
}


  // Get orders by status
  Stream<List<OrderModel>> getOrdersByStatus(OrderStatus status) {
    return Stream.fromFuture(currentUserId).asyncExpand((userId) {
      return _firestore
          .collection('orders')
          .where('user_id', isEqualTo: userId)
          .where('status', isEqualTo: status.toString().split('.').last)
          .orderBy('created_at', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data()))
            .toList();
      });
    });
  }

  // Cancel order
  // Future<bool> cancelOrder(String orderId) async {
  //   try {
  //     await updateOrderStatus(orderId, OrderStatus.cancelled);
  //     return true;
  //   } catch (e) {
  //     SecureLogger.error('Error cancelling order', e);
  //     return false;
  //   }
  // }

  // // Mark order as completed
  // Future<bool> completeOrder(String orderId) async {
  //   try {
  //     await updateOrderStatus(orderId, OrderStatus.completed);
  //     return true;
  //   } catch (e) {
  //     SecureLogger.error('Error completing order', e);
  //     return false;
  //   }
  // }
}
