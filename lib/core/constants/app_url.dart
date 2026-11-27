
class AppUrl {
  AppUrl._();

  // ============================================
  // BASE API URL
  // ============================================
  static const String baseUrl = 'https://api.christzone.in/api/store/';

  // ============================================
  // STORE APIs
  // ============================================
  static const String products = '${baseUrl}products/';
  static const String categories = '${baseUrl}categories/';
  static const String promotions = '${baseUrl}promotions1/';

  // Product variants
  static String productVariants(int productId) =>   '${products}$productId/variants/';

  static String variantDetails(int variantId) =>'${baseUrl}variants/$variantId/';

  // ============================================
  // WISHLIST APIs
  // ============================================
  static const String wishlist = '${baseUrl}wishlist/';
  static const String addToWishlist = wishlist;

  static String removeFromWishlist(int productId) => '${wishlist}$productId/';

  // ============================================
  // AUTHENTICATION APIs
  // ============================================
  static const String register = '${baseUrl}register/';
  static const String verifyOtp = '${baseUrl}verify-otp/';
  static const String resendOtp = '${baseUrl}resend-otp/';
  static const String login = '${baseUrl}login/';

  // ============================================
  // CUSTOMER PROFILE APIs
  // ============================================
  static const String profile = '${baseUrl}profile/';

  // ============================================
  // CART APIs
  // ============================================
  static const String cartAdd = '${baseUrl}cart/add/';
  static const String cartList = '${baseUrl}cart/list/';

  static String cartUpdate(int cartId) => '${baseUrl}cart/update/$cartId/';

  static String cartRemove(int cartId) =>'${baseUrl}cart/remove/$cartId/';

  // ============================================
  // BULK ORDER APIs
  // ============================================
  static const String bulkOrderEnquiry =  '${baseUrl}bulk-order-enquiry/';
  static const String myBulkOrderEnquiry =  '${baseUrl}my-bulk-order-enquiries/';

  // ============================================
  // CUSTOMIZATION APIs - CUSTOMER
  // ============================================

  // Submit customization enquiry
  // POST - Requires customer authentication
  static const String customizationEnquiry ='${baseUrl}customization-enquiry/';

  // Get logged-in customer's own enquiries
  // GET - Requires customer authentication
  static const String myCustomizationEnquiries ='${baseUrl}my/customization-enquiries/';

  // ============================================
  // CUSTOMIZATION APIs - ADMIN
  // ============================================

  // Get all customer customization enquiries
  // GET - Requires admin authentication
  static const String adminCustomizationEnquiries = '${baseUrl}admin/customization-enquiries/';

  // Update total quotation price for an enquiry
  // PATCH - Requires admin authentication
  // Use enquiry ID, NOT product ID
  static String adminCustomizationPrice(int enquiryId) => '${baseUrl}admin/customization-enquiries/$enquiryId/price/';
  static String adminBulkOrderPrice(int enquiryId) =>
    '${baseUrl}admin/bulk-order-enquiries/$enquiryId/price/';
    static String adminBulkOrderNotes(int enquiryId) =>
    '${baseUrl}admin/bulk-order-enquiries/$enquiryId/notes/';
  static const String adminBulkOrderEnquiries ='${baseUrl}admin/bulk-order-enquiries/';
  // ============================================
// CUSTOMER ORDER APIs
// ============================================

// Create order after customer clicks Place Order
// POST - Requires customer authentication
static const String createOrder ='${baseUrl}orders/create/';

// Get logged-in customer's order history
// GET - Requires customer authentication
static const String myOrders ='${baseUrl}orders/';

// Get details of a specific customer order
// GET - Requires customer authentication
static String orderDetails(int orderId) => '${baseUrl}orders/$orderId/';
// Cancel an eligible customer order
// PATCH - Requires customer authentication
static String cancelOrder(int orderId) =>  '${baseUrl}orders/$orderId/cancel/';

//razorpay
static const String createRazorpayOrder ='${baseUrl}orders/payment/razorpay/create/';
static const String verifyRazorpayPayment =
    '${baseUrl}orders/payment/razorpay/verify/';
}
