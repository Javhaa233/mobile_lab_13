class User {
  int? id;
  String? email;
  String? username;
  String? password;
  Name? name;
  Address? address;
  String? phone;

  User({
    this.id,
    this.email,
    this.username,
    this.password,
    this.name,
    this.address,
    this.phone,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json["id"],
      email: json["email"],
      username: json["username"],
      password: json["password"],
      name: json["name"] != null ? Name.fromJson(json["name"]) : null,
      address: json["address"] != null
          ? Address.fromJson(json["address"])
          : null,
      phone: json["phone"],
    );
  }
}

class Name {
  String? firstname;
  String? lastname;

  Name({this.firstname, this.lastname});

  factory Name.fromJson(Map<String, dynamic> json) {
    return Name(
      firstname: json["firstname"],
      lastname: json["lastname"],
    );
  }
}

class Address {
  String? city;
  String? street;
  int? number;
  String? zipcode;
  Geo? geolocation;

  Address({this.city, this.street, this.number, this.zipcode, this.geolocation});

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      city: json["city"],
      street: json["street"],
      number: json["number"],
      zipcode: json["zipcode"],
      geolocation: Geo.fromJson(json["geolocation"]),
    );
  }
}

class Geo {
  String? lat;
  String? long;

  Geo({this.lat, this.long});

  factory Geo.fromJson(Map<String, dynamic> json) {
    return Geo(
      lat: json["lat"],
      long: json["long"],
    );
  }
}
