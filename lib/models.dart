class User {
  int? id;
  String username;
  String password;

  User({this.id, required this.username, required this.password});

  Map<String, dynamic> toMap() {
    return {'id': id, 'username': username, 'password': password};
  }
}

class Sepatu {
  int? id;
  String merk;
  String model;
  int harga;
  int stok;
  String deskripsi;

  Sepatu({
    this.id,
    required this.merk,
    required this.model,
    required this.harga,
    required this.stok,
    required this.deskripsi,
  });

  // Konversi dari Object ke Map (untuk Database)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'merk': merk,
      'model': model,
      'harga': harga,
      'stok': stok,
      'deskripsi': deskripsi,
    };
  }

  // Konversi dari Map ke Object (dari Database)
  factory Sepatu.fromMap(Map<String, dynamic> map) {
    return Sepatu(
      id: map['id'],
      merk: map['merk'],
      model: map['model'],
      harga: map['harga'],
      stok: map['stok'],
      deskripsi: map['deskripsi'],
    );
  }
}