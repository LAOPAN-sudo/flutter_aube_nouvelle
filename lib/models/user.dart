class User {
  final int? id;
  final String? username;  // Rendre le nom d'utilisateur optionnel
  final String password;
  final String email;
  final String dateNaissance;

  User({
    this.id, 
    this.username,  // Rendre le nom d'utilisateur optionnel
    required this.password, 
    required this.email, 
    required this.dateNaissance
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'username': username ?? email.split('@')[0], // Utiliser l'email comme nom d'utilisateur si non fourni
        'password': password,
        'email': email,
        'dateNaissance': dateNaissance,
      };

  factory User.fromMap(Map<String, dynamic> map) => User(
        id: map['id'] as int?,
        username: map['username'] as String?,
        password: map['password'] as String,
        email: map['email'] as String,
        dateNaissance: map['dateNaissance'] as String,
      );
}
