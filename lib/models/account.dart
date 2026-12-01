/// A local (on-device) account. The password itself is never stored, only a
/// salted hash. Pure Dart, no Flutter imports.
class Account {
  const Account({
    required this.name,
    required this.email,
    required this.salt,
    required this.passwordHash,
  });

  final String name;
  final String email;
  final String salt;
  final String passwordHash;

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'salt': salt,
    'passwordHash': passwordHash,
  };

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      name: json['name'].toString(),
      email: json['email'].toString(),
      salt: json['salt'].toString(),
      passwordHash: json['passwordHash'].toString(),
    );
  }
}
