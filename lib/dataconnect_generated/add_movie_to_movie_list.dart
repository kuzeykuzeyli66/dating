part of 'generated.dart';

class AddMovieToMovieListVariablesBuilder {
  String movieListId;
  String movieId;
  int position;
  Optional<String> _note = Optional.optional(nativeFromJson, nativeToJson);

  final FirebaseDataConnect _dataConnect;  AddMovieToMovieListVariablesBuilder note(String? t) {
   _note.value = t;
   return this;
  }

  AddMovieToMovieListVariablesBuilder(this._dataConnect, {required  this.movieListId,required  this.movieId,required  this.position,});
  Deserializer<AddMovieToMovieListData> dataDeserializer = (dynamic json)  => AddMovieToMovieListData.fromJson(jsonDecode(json));
  Serializer<AddMovieToMovieListVariables> varsSerializer = (AddMovieToMovieListVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<AddMovieToMovieListData, AddMovieToMovieListVariables>> execute() {
    return ref().execute();
  }

  MutationRef<AddMovieToMovieListData, AddMovieToMovieListVariables> ref() {
    AddMovieToMovieListVariables vars= AddMovieToMovieListVariables(movieListId: movieListId,movieId: movieId,position: position,note: _note,);
    return _dataConnect.mutation("AddMovieToMovieList", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class AddMovieToMovieListMovieListItemInsert {
  final String id;
  AddMovieToMovieListMovieListItemInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final AddMovieToMovieListMovieListItemInsert otherTyped = other as AddMovieToMovieListMovieListItemInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  AddMovieToMovieListMovieListItemInsert({
    required this.id,
  });
}

@immutable
class AddMovieToMovieListData {
  final AddMovieToMovieListMovieListItemInsert movieListItem_insert;
  AddMovieToMovieListData.fromJson(dynamic json):
  
  movieListItem_insert = AddMovieToMovieListMovieListItemInsert.fromJson(json['movieListItem_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final AddMovieToMovieListData otherTyped = other as AddMovieToMovieListData;
    return movieListItem_insert == otherTyped.movieListItem_insert;
    
  }
  @override
  int get hashCode => movieListItem_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['movieListItem_insert'] = movieListItem_insert.toJson();
    return json;
  }

  AddMovieToMovieListData({
    required this.movieListItem_insert,
  });
}

@immutable
class AddMovieToMovieListVariables {
  final String movieListId;
  final String movieId;
  final int position;
  late final Optional<String>note;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  AddMovieToMovieListVariables.fromJson(Map<String, dynamic> json):
  
  movieListId = nativeFromJson<String>(json['movieListId']),
  movieId = nativeFromJson<String>(json['movieId']),
  position = nativeFromJson<int>(json['position']) {
  
  
  
  
  
    note = Optional.optional(nativeFromJson, nativeToJson);
    note.value = json['note'] == null ? null : nativeFromJson<String>(json['note']);
  
  }
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final AddMovieToMovieListVariables otherTyped = other as AddMovieToMovieListVariables;
    return movieListId == otherTyped.movieListId && 
    movieId == otherTyped.movieId && 
    position == otherTyped.position && 
    note == otherTyped.note;
    
  }
  @override
  int get hashCode => Object.hashAll([movieListId.hashCode, movieId.hashCode, position.hashCode, note.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['movieListId'] = nativeToJson<String>(movieListId);
    json['movieId'] = nativeToJson<String>(movieId);
    json['position'] = nativeToJson<int>(position);
    if(note.state == OptionalState.set) {
      json['note'] = note.toJson();
    }
    return json;
  }

  AddMovieToMovieListVariables({
    required this.movieListId,
    required this.movieId,
    required this.position,
    required this.note,
  });
}

