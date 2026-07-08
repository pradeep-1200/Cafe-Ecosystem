// lib/screens/menu/dialogs/create_offer_dialog.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/cafe_item.dart';
import '../../../models/offer.dart';
import '../../../providers/cafe_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';

class CreateOfferDialog extends StatefulWidget {
  final CafeItem item;

  const CreateOfferDialog({
    super.key,
    required this.item,
  });

  @override
  State<CreateOfferDialog> createState() => _CreateOfferDialogState();
}

class _CreateOfferDialogState extends State<CreateOfferDialog> {
  final _formKey = GlobalKey<FormState>();
  final _offerNameController = TextEditingController();
  final _offerPriceController = TextEditingController();
  final _scrollController = ScrollController();
  
  // Add focus nodes for better keyboard handling
  final _offerNameFocusNode = FocusNode();
  final _offerPriceFocusNode = FocusNode();
  
  bool _isLoading = false;
  double _discountPercentage = 0.0;

  @override
  void initState() {
    super.initState();
    _offerPriceController.addListener(_calculateDiscount);
    
    // Add listeners for keyboard handling
    _offerNameFocusNode.addListener(() {
      if (_offerNameFocusNode.hasFocus) {
        _scrollToField(0);
      }
    });
    
    _offerPriceFocusNode.addListener(() {
      if (_offerPriceFocusNode.hasFocus) {
        _scrollToField(1);
      }
    });
  }

  @override
  void dispose() {
    _offerNameController.dispose();
    _offerPriceController.dispose();
    _scrollController.dispose();
    _offerNameFocusNode.dispose();
    _offerPriceFocusNode.dispose();
    super.dispose();
  }

  void _calculateDiscount() {
    final offerPrice = double.tryParse(_offerPriceController.text) ?? 0.0;
    if (offerPrice > 0 && offerPrice < widget.item.price) {
      setState(() {
        _discountPercentage = ((widget.item.price - offerPrice) / widget.item.price) * 100;
      });
    } else {
      setState(() {
        _discountPercentage = 0.0;
      });
    }
  }

  void _scrollToField(int fieldIndex) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        double keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
        if (keyboardHeight > 0) {
          double scrollOffset;
          switch (fieldIndex) {
            case 0: // Offer name field
              scrollOffset = 100.0;
              break;
            case 1: // Offer price field
              scrollOffset = 200.0;
              break;
            default:
              scrollOffset = 100.0;
          }
          _scrollController.animateTo(
            scrollOffset,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.scaffoldBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.85, // Increased to better accommodate keyboard
        minChildSize: 0.6,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.mediumGray,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Create Offer',
                        style: TextStyles.heading3.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Content
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.fromLTRB(
                    20, 
                    0, 
                    20, 
                    MediaQuery.of(context).viewInsets.bottom + 20, // Dynamic bottom padding
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Item Preview
                        _buildItemPreview(),
                        const SizedBox(height: 24),
                        // Offer Form
                        _buildOfferForm(),
                        const SizedBox(height: 24),
                        // Price Comparison
                        _buildPriceComparison(),
                        const SizedBox(height: 32),
                        // Create Offer Button
                        _buildCreateOfferButton(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildItemPreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.mediumGray.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          // Item Image
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.mediumGray.withOpacity(0.3),
              ),
            ),
            child: widget.item.imageUrl != null && widget.item.imageUrl!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.network(
                      widget.item.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.fastfood,
                          color: AppColors.primaryOrange,
                          size: 24,
                        );
                      },
                    ),
                  )
                : Icon(
                    Icons.fastfood,
                    color: AppColors.primaryOrange,
                    size: 24,
                  ),
          ),
          const SizedBox(width: 16),
          // Item Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.item.name,
                  style: TextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Current Price: ₹${widget.item.price.toStringAsFixed(0)}',
                  style: TextStyles.bodyMedium.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Offer Details',
          style: TextStyles.heading3.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        // Offer Name Field
        _buildTextField(
          controller: _offerNameController,
          focusNode: _offerNameFocusNode,
          label: 'Offer Name',
          hint: 'e.g., Weekend Special, Happy Hours',
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Offer name is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        // Offer Price Field
        _buildTextField(
          controller: _offerPriceController,
          focusNode: _offerPriceFocusNode,
          label: 'Offer Price',
          hint: 'Enter discounted price',
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Offer price is required';
            }
            final price = double.tryParse(value);
            if (price == null || price <= 0) {
              return 'Enter a valid price';
            }
            if (price >= widget.item.price) {
              return 'Offer price must be less than current price';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.primaryText,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: AppColors.lightGray,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.mediumGray.withOpacity(0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.primaryOrange,
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceComparison() {
    final offerPrice = double.tryParse(_offerPriceController.text) ?? 0.0;
    final savings = offerPrice > 0 ? widget.item.price - offerPrice : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.success.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Original Price',
                    style: TextStyles.bodySmall.copyWith(
                      color: AppColors.secondaryText,
                    ),
                  ),
                  Text(
                    '₹${widget.item.price.toStringAsFixed(0)}',
                    style: TextStyles.bodyLarge.copyWith(
                      decoration: offerPrice > 0 ? TextDecoration.lineThrough : null,
                      color: offerPrice > 0 ? AppColors.secondaryText : AppColors.primaryText,
                    ),
                  ),
                ],
              ),
              if (offerPrice > 0) ...[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Offer Price',
                      style: TextStyles.bodySmall.copyWith(
                        color: AppColors.secondaryText,
                      ),
                    ),
                    Text(
                      '₹${offerPrice.toStringAsFixed(0)}',
                      style: TextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
          if (offerPrice > 0 && _discountPercentage > 0) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.success,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'You Save ₹${savings.toStringAsFixed(0)} (${_discountPercentage.toStringAsFixed(1)}% OFF)',
                style: TextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCreateOfferButton() {
    return Consumer<CafeProvider>(
      builder: (context, provider, child) {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: (_isLoading || provider.isLoading) ? null : _createOffer,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading || provider.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  )
                : Text(
                    'Create Offer',
                    style: TextStyles.bodyLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        );
      },
    );
  }

  Future<void> _createOffer() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final provider = context.read<CafeProvider>();
      final offerPrice = double.parse(_offerPriceController.text.trim());

      final offer = Offer(
        id: '',
        itemId: widget.item.id,
        itemName: widget.item.name,
        itemImage: widget.item.imageUrl,
        offerName: _offerNameController.text.trim(),
        originalPrice: widget.item.price,
        offerPrice: offerPrice,
        discountPercentage: _discountPercentage,
        createdAt: DateTime.now(),
      );

      final success = await provider.createOffer(offer);

      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Offer "${offer.offerName}" created successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Failed to create offer'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}
