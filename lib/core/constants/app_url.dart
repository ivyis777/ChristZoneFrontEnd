
class AppUrl {
  // BASE API URL
  static const String baseUrl = 'https://api.christzone.in/api/store/';
  
  // STORE APIs
  static const String products = '${baseUrl}products/';
  static const String categories = '${baseUrl}categories/';
  static const String promotions = '${baseUrl}promotions1/';

  // Product variants
  static String productVariants(int productId) =>   '${products}$productId/variants/';
  static String variantDetails(int variantId) =>'${baseUrl}variants/$variantId/';

  // WISHLIST APIs
  static const String wishlist = '${baseUrl}wishlist/';
  static const String addToWishlist = wishlist;
  static String removeFromWishlist(int productId) => '${wishlist}$productId/';

  // AUTHENTICATION APIs
  static const String register = '${baseUrl}register/';
  static const String verifyOtp = '${baseUrl}verify-otp/';
  static const String resendOtp = '${baseUrl}resend-otp/';
  static const String login = '${baseUrl}login/';
  static const String resetPassword = '${baseUrl}reset-password/';
  static const String forgotPassword ='${baseUrl}forgot-password/';

  // CUSTOMER PROFILE APIs
  static const String profile = '${baseUrl}profile/';

  //contact us
  static const String contactUs ='${baseUrl}contact-us/';

  // CART APIs
  static const String cartAdd = '${baseUrl}cart/add/';
  static const String cartList = '${baseUrl}cart/list/';
  static String cartUpdate(int cartId) => '${baseUrl}cart/update/$cartId/';
  static String cartRemove(int cartId) =>'${baseUrl}cart/remove/$cartId/';

  // BULK ORDER APIs
  static const String bulkOrderEnquiry =  '${baseUrl}bulk-order-enquiry/';
  static const String myBulkOrderEnquiry =  '${baseUrl}my-bulk-order-enquiries/';

  // CUSTOMIZATION APIs - CUSTOMER
  static const String customizationEnquiry ='${baseUrl}customization-enquiry/';
  static const String myCustomizationEnquiries ='${baseUrl}my/customization-enquiries/';

  // ADMIN Endpoints
  static const String adminCustomizationEnquiries = '${baseUrl}admin/customization-enquiries/';
  static String adminCustomizationPrice(int enquiryId) => '${baseUrl}admin/customization-enquiries/$enquiryId/price/';
  static String adminBulkOrderPrice(int enquiryId) => '${baseUrl}admin/bulk-order-enquiries/$enquiryId/price/';
  static String adminBulkOrderNotes(int enquiryId) =>'${baseUrl}admin/bulk-order-enquiries/$enquiryId/notes/';
  static const String adminBulkOrderEnquiries ='${baseUrl}admin/bulk-order-enquiries/';

// CUSTOMER ORDER APIs
static const String createOrder ='${baseUrl}orders/create/';
static const String myOrders ='${baseUrl}orders/';
static String orderDetails(int orderId) => '${baseUrl}orders/$orderId/';
static String cancelOrder(int orderId) =>  '${baseUrl}orders/$orderId/cancel/';

//razorpay
static const String createRazorpayOrder ='${baseUrl}orders/payment/razorpay/create/';
static const String verifyRazorpayPayment ='${baseUrl}orders/payment/razorpay/verify/';

// CUSTOMER COUPON APIs
static const String availableCoupons = '${baseUrl}coupons/';
static const String couponDetails = '${baseUrl}coupons/code/';
static const String applyCoupon = '${baseUrl}coupons/apply/';
static const String removeCoupon = '${baseUrl}coupons/remove/';
}
