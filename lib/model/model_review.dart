class ModelReview {
  final String id;
  final int productId;
  final String review;
  final int rating;

  ModelReview({
    required this.id,
    required this.productId,
    required this.review,
    required this.rating,
  });

  factory ModelReview.fromJson(Map<String, dynamic> json) {
    return ModelReview(
      id: json['id'] ?? '',
      productId: json['product_id'] ?? 0,
      review: json['review'] ?? '',
      rating: json['rating'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'product_id': productId,
        'review': review,
        'rating': rating,
      };
}
