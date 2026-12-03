import 'package:shop/src/internal.dart';
import 'package:shop/src/constants.dart';
import 'package:test/test.dart';

void main() {
  group('Core Functions Tests', () {
    test('#1. Product should be created with correct properties', () {
      final product = Product(AppConstants.defaultLaptopId, AppConstants.defaultLaptopName, AppConstants.defaultLaptopPrice);
      expect(product.id, AppConstants.defaultLaptopId);
      expect(product.name, AppConstants.defaultLaptopName);
      expect(product.price, AppConstants.defaultLaptopPrice);
    });

    test('#2. calculateSubtotal should sum all cart items', () {
      final cart = [
        Product(AppConstants.defaultLaptopId, AppConstants.defaultLaptopName, AppConstants.defaultLaptopPrice),
        Product(AppConstants.defaultSmartphoneId, AppConstants.defaultSmartphoneName, AppConstants.defaultSmartphonePrice),
        Product(AppConstants.defaultHeadphonesId, AppConstants.defaultHeadphonesName, AppConstants.defaultHeadphonesPrice),
      ];
      final expected = AppConstants.defaultLaptopPrice + AppConstants.defaultSmartphonePrice + AppConstants.defaultHeadphonesPrice;
      expect(calculateSubtotal(cart), closeTo(expected, 0.01));
    });

    test('#3. getDiscountRate should return correct rates', () {
      expect(getDiscountRate(0, 0.0), AppConstants.noDiscountRate);
      expect(getDiscountRate(1, 999.99), AppConstants.noDiscountRate);
      expect(getDiscountRate(2, 100.0), AppConstants.discountTier2Rate);
      expect(getDiscountRate(4, 100.0), AppConstants.discountTier4Rate);
      expect(getDiscountRate(10, 500.0), AppConstants.discountTier4Rate);
    });

    test('#3b. getDiscountRate should apply premium rate for 4+ items and >= 1000', () {
      expect(getDiscountRate(4, AppConstants.precioalto), AppConstants.discountpricehigh);
      expect(getDiscountRate(4, 999.99), AppConstants.discountTier4Rate);
      expect(getDiscountRate(10, 5000.0), AppConstants.discountpricehigh);
      // High value but fewer than 4 items: no premium tier
      expect(getDiscountRate(2, 1499.49), AppConstants.discountTier2Rate);
      expect(getDiscountRate(3, 2000.0), AppConstants.discountTier2Rate);
    });

    test('#4. calculateDiscountAmount should compute discount correctly', () {
      expect(calculateDiscountAmount(100.0, 0.00),   0.0);
      expect(calculateDiscountAmount(100.0, 0.10), closeTo(10.0, 0.01));
      expect(calculateDiscountAmount(100.0, 0.20), closeTo(20.0, 0.01));
    });

    test('#5. calculateFinalTotal should subtract discount from subtotal', () {
      expect(calculateFinalTotal(100.0, 0.0), 100.0);
      expect(calculateFinalTotal(100.0, 10.0), 90.0);
      expect(calculateFinalTotal(999.99, 99.99), closeTo(900.0, 0.01));
    });

    test('#6. findProductById should locate products correctly', () {
      final catalog = [
        Product(AppConstants.defaultLaptopId, AppConstants.defaultLaptopName, AppConstants.defaultLaptopPrice),
        Product(AppConstants.defaultSmartphoneId, AppConstants.defaultSmartphoneName, AppConstants.defaultSmartphonePrice),
        Product(AppConstants.defaultHeadphonesId, AppConstants.defaultHeadphonesName, AppConstants.defaultHeadphonesPrice),
      ];
      expect(findProductById(catalog, AppConstants.defaultLaptopId)?.name, AppConstants.defaultLaptopName);
      expect(findProductById(catalog, AppConstants.defaultHeadphonesId)?.name, AppConstants.defaultHeadphonesName);
      expect(findProductById(catalog, 5), isNull);
      expect(findProductById(catalog, 0), isNull);
    });

    test('#7. validateProductId should accept valid IDs and reject invalid ones', () {
      expect(validateProductId('1', 4), 1);
      expect(validateProductId('4', 4), 4);
      expect(validateProductId('0', 4), isNull);
      expect(validateProductId('5', 4), isNull);
      expect(validateProductId('abc', 4), isNull);
      expect(validateProductId(null, 4), isNull);
    });
  });

  group('Integration Tests', () {
    test('#8. should calculate 2-item purchase correctly', () {
      final cart = [
        Product(AppConstants.defaultLaptopId, AppConstants.defaultLaptopName, AppConstants.defaultLaptopPrice),
        Product(AppConstants.defaultSmartphoneId, AppConstants.defaultSmartphoneName, AppConstants.defaultSmartphonePrice),
      ];
      final subtotal = calculateSubtotal(cart);
      final discountRate = getDiscountRate(cart.length, subtotal);
      final discountAmount = calculateDiscountAmount(subtotal, discountRate);
      final finalTotal = calculateFinalTotal(subtotal, discountAmount);

      expect(subtotal, closeTo(1499.49, 0.01));
      expect(discountRate, AppConstants.discountTier2Rate);
      expect(finalTotal, closeTo(1349.54, 0.01));
    });

    test('#9. should calculate 4-item purchase >= 1000 with 30% discount', () {
      final catalog = [
        Product(AppConstants.defaultLaptopId, AppConstants.defaultLaptopName, AppConstants.defaultLaptopPrice),
        Product(AppConstants.defaultSmartphoneId, AppConstants.defaultSmartphoneName, AppConstants.defaultSmartphonePrice),
        Product(AppConstants.defaultHeadphonesId, AppConstants.defaultHeadphonesName, AppConstants.defaultHeadphonesPrice),
        Product(AppConstants.defaultMouseId, AppConstants.defaultMouseName, AppConstants.defaultMousePrice),
      ];
      final subtotal = calculateSubtotal(catalog);
      final discountRate = getDiscountRate(catalog.length, subtotal);
      final discountAmount = calculateDiscountAmount(subtotal, discountRate);
      final finalTotal = calculateFinalTotal(subtotal, discountAmount);

      expect(subtotal, closeTo(1614.39, 0.01));
      expect(discountRate, AppConstants.discountpricehigh);
      expect(finalTotal, closeTo(1130.07, 0.01));
    });

    test('#9b. should calculate 4-item purchase < 1000 with 20% discount', () {
      final cart = [
        Product(AppConstants.defaultSmartphoneId, AppConstants.defaultSmartphoneName, AppConstants.defaultSmartphonePrice),
        Product(AppConstants.defaultHeadphonesId, AppConstants.defaultHeadphonesName, AppConstants.defaultHeadphonesPrice),
        Product(AppConstants.defaultMouseId, AppConstants.defaultMouseName, AppConstants.defaultMousePrice),
        Product(AppConstants.defaultMouseId, AppConstants.defaultMouseName, AppConstants.defaultMousePrice),
      ];
      final subtotal = calculateSubtotal(cart);
      final discountRate = getDiscountRate(cart.length, subtotal);
      final discountAmount = calculateDiscountAmount(subtotal, discountRate);
      final finalTotal = calculateFinalTotal(subtotal, discountAmount);

      expect(subtotal, closeTo(639.40, 0.01));
      expect(discountRate, AppConstants.discountTier4Rate);
      expect(finalTotal, closeTo(511.52, 0.01));
    });

    test('#10. should calculate 1-item purchase with no discount', () {
      final cart = [
        Product(AppConstants.defaultLaptopId, AppConstants.defaultLaptopName, AppConstants.defaultLaptopPrice),
      ];
      final subtotal = calculateSubtotal(cart);
      final discountRate = getDiscountRate(cart.length, subtotal);
      final discountAmount = calculateDiscountAmount(subtotal, discountRate);
      final finalTotal = calculateFinalTotal(subtotal, discountAmount);

      expect(subtotal, closeTo(AppConstants.defaultLaptopPrice, 0.01));
      expect(discountRate, AppConstants.noDiscountRate);
      expect(discountAmount, 0.0);
      expect(finalTotal, closeTo(AppConstants.defaultLaptopPrice, 0.01));
    });
  });
}
