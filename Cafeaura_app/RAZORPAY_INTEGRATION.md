# Razorpay Integration for CafeAura

## Overview
This document describes the Razorpay payment gateway integration in the CafeAura Flutter application.

## Configuration

### Current Setup
- **Key ID**: `rzp_test_jX6ztIo6CbZbcS` (Test mode)
- **Currency**: INR
- **Business Name**: CafeAura

## Files Structure

### 1. Configuration File
**Path**: `lib/core/config/razorpay_config.dart`
- Contains Razorpay key and configuration settings
- Theme customization
- Business details

### 2. Payment Service
**Path**: `lib/services/payment_service.dart`
- Handles Razorpay initialization
- Payment callbacks (success, error, external wallet)
- Order ID generation
- Checkout opening logic

### 3. Payment Screen
**Path**: `lib/screens/payment_screen.dart`
- Complete payment flow UI
- Customer details collection
- Multiple payment methods support:
  - Razorpay (Cards, UPI, Wallets)
  - Direct UPI
  - Cash on Delivery (COD)
- Order summary and items display

### 4. Test Screen
**Path**: `lib/test_razorpay.dart`
- Standalone test screen for Razorpay integration
- Quick payment testing without full cart flow

## Features Implemented

✅ **Razorpay Checkout Integration**
- Full checkout flow with prefilled customer details
- Support for all Razorpay payment methods

✅ **Multiple Payment Options**
- Razorpay (All methods)
- Direct UPI payment
- Cash on Delivery

✅ **Order Management**
- Order ID generation
- Order notes with cart items
- Payment amount calculation with delivery fees

✅ **User Experience**
- Form validation for customer details
- Loading states during payment processing
- Success/Error dialogs
- Payment method selection UI

## Testing

### Test Credentials
Use these test credentials for testing payments:

**Test Cards:**
- Card Number: `4111 1111 1111 1111`
- Expiry: Any future date
- CVV: Any 3 digits

**Test UPI:**
- UPI ID: `success@razorpay` (for successful payment)
- UPI ID: `failure@razorpay` (for failed payment)

### How to Test
1. Add items to cart in the app
2. Navigate to payment screen
3. Fill in customer details
4. Select Razorpay as payment method
5. Click "Pay" button
6. Use test credentials in Razorpay checkout

## Important Notes

### Security
- ⚠️ **NEVER** store Razorpay Secret Key in the app
- Secret key should only be on backend server
- Current implementation uses test key

### Production Checklist
Before going to production:
1. [ ] Replace test key with production key
2. [ ] Implement backend API for order creation
3. [ ] Add payment verification on backend
4. [ ] Implement webhook handling
5. [ ] Add proper error logging
6. [ ] Test all payment scenarios

### Backend Requirements
For production, you need a backend that:
1. Creates orders using Razorpay Orders API
2. Verifies payment signatures
3. Handles webhooks for payment status
4. Stores transaction records

## API Flow (Production)

```
1. App → Backend: Create order request
2. Backend → Razorpay: Create order API call
3. Backend → App: Return order_id
4. App → Razorpay: Open checkout with order_id
5. User completes payment
6. Razorpay → App: Payment response
7. App → Backend: Verify payment
8. Backend → App: Confirmation
```

## Troubleshooting

### Common Issues

1. **Razorpay not opening**
   - Check if key ID is correct
   - Ensure internet connection
   - Check if amount is > 0

2. **Payment failing**
   - Verify test credentials
   - Check network connectivity
   - Ensure all required fields are filled

3. **App crashes on payment**
   - Check if Razorpay package is properly installed
   - Run `flutter pub get`
   - Clean and rebuild: `flutter clean && flutter pub get`

## Support
- [Razorpay Documentation](https://razorpay.com/docs/)
- [Flutter Plugin Documentation](https://pub.dev/packages/razorpay_flutter)
- [Test Payment Documentation](https://razorpay.com/docs/payments/test-card-details/)
