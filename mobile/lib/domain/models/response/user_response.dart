class User {
  int? id;
  String? email;
  String? name;
  String? companyName;

  User({this.id, this.email, this.name, this.companyName});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    email = json['email'];
    name = json['name'];
    companyName = json['company_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['email'] = email;
    data['name'] = name;
    data['company_name'] = companyName;
    return data;
  }
}
