
class UserInfo {
  String name;
  String ein;
  String workstation;
  String supervisorName;
  String supervisorEmail;
  String ccEmail;
  String greeting;

  UserInfo({
    required this.name,
    required this.ein,
    required this.workstation,
    required this.supervisorName,
    required this.supervisorEmail,
    required this.ccEmail,
    required this.greeting,
  });

  Map<String, dynamic> toMap() => {
    'name': name,
    'ein': ein,
    'workstation': workstation,
    'supervisorName': supervisorName,
    'supervisorEmail': supervisorEmail,
    'ccEmail': ccEmail,
    'greeting': greeting,
  };

  factory UserInfo.fromMap(Map<String, dynamic> map) => UserInfo(
    name: map['name'],
    ein: map['ein'],
    workstation: map['workstation'],
    supervisorName: map['supervisorName'],
    supervisorEmail: map['supervisorEmail'],
    ccEmail: map['ccEmail'],
    greeting: map['greeting'],
  );
}
