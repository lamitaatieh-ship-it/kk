import 'package:flutter/cupertino.dart';

class WishlistModel with ChangeNotifier {
  final String id, productId;

  WishlistModel({// Unique ID for the wishlist item
    required this.id,// ID of the wishlist item (Firestore document ID)
    required this.productId,// ID of the product in the wishlist
  });
}
