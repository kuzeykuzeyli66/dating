part of 'generated.dart';

class CreateUserWithDisplayNameVariablesBuilder {
  String displayName;
  Optional<String> _email = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _photoUrl = Optional.optional(nativeFromJson, nativeToJson);

  final FirebaseDataConnect _dataConnect;  CreateUserWithDisplayNameVariablesBuilder email(String? t) {
   _email.value = t;
   return this;
  }
  CreateUserWithDisplayNameVariablesBuilder photoUrl(String? t) {
   _photoUrl.value = t;
   return this;
  }

  CreateUserWithDisplayNameVariablesBuilder(this._dataConnect, {required  this.displayName,});
  Deserializer<CreateUserWithDisplayNameData> dataDeserializer = (dynamic json)  => CreateUserWithDisplayNameData.fromJson(jsonDecode(json));
  Serializer<CreateUserWithDisplayNameVariables> varsSerializer = (CreateUserWithDisplayNameVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<CreateUserWithDisplayNameData, CreateUserWithDisplayNameVariables>> execute() {
    return ref().execute();
  }

  MutationRef<CreateUserWithDisplayNameData, CreateUserWithDisplayNameVariables> ref() {
    CreateUserWithDisplayNameVariables vars= CreateUserWithDisplayNameVariables(displayName: displayName,email: _email,photoUrl: _photoUrl,);
    return _dataConnect.mutation("CreateUserWithDisplayName", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class CreateUserWithDisplayNameUserInsert {
  final String id;
  CreateUserWithDisplayNameUserInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateUserWithDisplayNameUserInsert otherTyped = other as CreateUserWithDisplayNameUserInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  CreateUserWithDisplayNameUserInsert({
    required this.id,
  });
}

@immutable
class CreateUserWithDisplayNameData {
  final CreateUserWithDisplayNameUserInsert user_insert;
  CreateUserWithDisplayNameData.fromJson(dynamic json):
  
  user_insert = CreateUserWithDisplayNameUserInsert.fromJson(json['user_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateUserWithDisplayNameData otherTyped = other as CreateUserWithDisplayNameData;
    return user_insert == otherTyped.user_insert;
    
  }
  @override
  int get hashCode => user_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['user_insert'] = user_insert.toJson();
    return json;
  }

  CreateUserWithDisplayNameData({
    required this.user_insert,
  });
}

@immutable
class CreateUserWithDisplayNameVariables {
  final String displayName;
  late final Optional<String>email;
  late final Optional<String>photoUrl;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  CreateUserWithDisplayNameVariables.fromJson(Map<String, dynamic> json):
  
  displayName = nativeFromJson<String>(json['displayName']) {
  
  
  
    email = Optional.optional(nativeFromJson, nativeToJson);
    email.value = json['email'] == null ? null : nativeFromJson<String>(json['email']);
  
  
    photoUrl = Optional.optional(nativeFromJson, nativeToJson);
    photoUrl.value = json['photoUrl'] == null ? null : nativeFromJson<String>(json['photoUrl']);
  
  }
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateUserWithDisplayNameVariables otherTyped = other as CreateUserWithDisplayNameVariables;
    return displayName == otherTyped.displayName && 
    email == otherTyped.email && 
    photoUrl == otherTyped.photoUrl;
    
  }
  @override
  int get hashCode => Object.hashAll([displayName.hashCode, email.hashCode, photoUrl.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['displayName'] = nativeToJson<String>(displayName);
    if(email.state == OptionalState.set) {
      json['email'] = email.toJson();
    }
    if(photoUrl.state == OptionalState.set) {
      json['photoUrl'] = photoUrl.toJson();
    }
    return json;
  }

  CreateUserWithDisplayNameVariables({
    required this.displayName,
    required this.email,
    required this.photoUrl,
  });
}

