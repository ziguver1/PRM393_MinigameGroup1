class UserModel {
  final String email;
  final String password;
  double balance;

  UserModel({
    required this.email,
    required this.password,
    this.balance = 100.0,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
        'balance': balance,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        email: json['email'] as String,
        password: json['password'] as String,
        balance: (json['balance'] as num).toDouble(),
      );
}
