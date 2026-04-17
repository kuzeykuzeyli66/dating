part of 'generated.dart';

class GetPublicMovieListsVariablesBuilder {
  
  final FirebaseDataConnect _dataConnect;
  GetPublicMovieListsVariablesBuilder(this._dataConnect, );
  Deserializer<GetPublicMovieListsData> dataDeserializer = (dynamic json)  => GetPublicMovieListsData.fromJson(jsonDecode(json));
  
  Future<QueryResult<GetPublicMovieListsData, void>> execute() {
    return ref().execute();
  }

  QueryRef<GetPublicMovieListsData, void> ref() {
    
    return _dataConnect.query("GetPublicMovieLists", dataDeserializer, emptySerializer, null);
  }
}

@immutable
class GetPublicMovieListsMovieLists {
  final String id;
  final String name;
  final String? description;
  final GetPublicMovieListsMovieListsUser user;
  GetPublicMovieListsMovieLists.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  name = nativeFromJson<String>(json['name']),
  description = json['description'] == null ? null : nativeFromJson<String>(json['description']),
  user = GetPublicMovieListsMovieListsUser.fromJson(json['user']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetPublicMovieListsMovieLists otherTyped = other as GetPublicMovieListsMovieLists;
    return id == otherTyped.id && 
    name == otherTyped.name && 
    description == otherTyped.description && 
    user == otherTyped.user;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, name.hashCode, description.hashCode, user.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['name'] = nativeToJson<String>(name);
    if (description != null) {
      json['description'] = nativeToJson<String?>(description);
    }
    json['user'] = user.toJson();
    return json;
  }

  GetPublicMovieListsMovieLists({
    required this.id,
    required this.name,
    this.description,
    required this.user,
  });
}

@immutable
class GetPublicMovieListsMovieListsUser {
  final String id;
  final String displayName;
  GetPublicMovieListsMovieListsUser.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  displayName = nativeFromJson<String>(json['displayName']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetPublicMovieListsMovieListsUser otherTyped = other as GetPublicMovieListsMovieListsUser;
    return id == otherTyped.id && 
    displayName == otherTyped.displayName;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, displayName.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['displayName'] = nativeToJson<String>(displayName);
    return json;
  }

  GetPublicMovieListsMovieListsUser({
    required this.id,
    required this.displayName,
  });
}

@immutable
class GetPublicMovieListsData {
  final List<GetPublicMovieListsMovieLists> movieLists;
  GetPublicMovieListsData.fromJson(dynamic json):
  
  movieLists = (json['movieLists'] as List<dynamic>)
        .map((e) => GetPublicMovieListsMovieLists.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetPublicMovieListsData otherTyped = other as GetPublicMovieListsData;
    return movieLists == otherTyped.movieLists;
    
  }
  @override
  int get hashCode => movieLists.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['movieLists'] = movieLists.map((e) => e.toJson()).toList();
    return json;
  }

  GetPublicMovieListsData({
    required this.movieLists,
  });
}

