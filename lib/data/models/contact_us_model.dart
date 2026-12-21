class ContactUsRequest {
  final String fullName;
  final String phoneNumber;
  final String emailAddress;
  final String subject;
  final String message;

  ContactUsRequest({
    required this.fullName,
    required this.phoneNumber,
    required this.emailAddress,
    required this.subject,
    required this.message,
  });

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'phone_number': phoneNumber,
      'email_address': emailAddress,
      'subject': subject,
      'message': message,
    };
  }
}

class ContactUsResponse {
  final String message;

  ContactUsResponse({required this.message});

  factory ContactUsResponse.fromJson(Map<String, dynamic> json) {
    return ContactUsResponse(
      message: json['message']?.toString() ?? 'Your message was submitted successfully.',
    );
  }
}