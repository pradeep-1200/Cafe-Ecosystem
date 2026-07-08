import 'package:cafeaura/features/home/models/cart_model.dart';
import 'package:cafeaura/services/firebase_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentService {
  final CollectionReference payment = FirebaseFirestore.instance.collection("payment");
  final FirebaseService firebaseService = FirebaseService();

  Future<String> getNewPaymentId() async {
    try{
      QuerySnapshot snapshot = await payment.get();
      String paymentId = "pay_"+(snapshot.docs.length + 1).toString();

      return paymentId;
    }
    catch(e){
      print(e);
      
    }
    return "";
  }


Future<String> afterPaymentSuccess(
  String paymentId, 
  double totalAmount, 
  List<CartItem> cartItems, 
  int quantity, 
  String userId
) async {
  try {
    String orderId = await firebaseService.createOrder(
      cartItems: cartItems, 
      totalAmount: totalAmount, 
      userId: userId, 
      paymentId: paymentId, 
      quantity: quantity
    );
    
    await firebaseService.createpayment(paymentId, orderId, totalAmount);
    
    return orderId; // Return order ID for further use
  } catch (e) {
    print(e);
    rethrow;
  }
}
}