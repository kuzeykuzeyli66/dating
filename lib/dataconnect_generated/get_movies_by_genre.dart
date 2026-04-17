part of 'generated.dart';

class GetMoviesByGenreVariablesBuilder {
  String genre;

  final FirebaseDataConnect _dataConnect;
  GetMoviesByGenreVariablesBuilder(this._dataConnect, {required  this.genre,});
  Deserializer<GetMoviesByGenreData> dataDeserializer = (dynamic json)  => GetMoviesByGenreData.fromJson(jsonDecode(json));
  Serializer<GetMoviesByGenreVariables> varsSerializer = (GetMoviesByGenreVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<GetMoviesByGenreData, GetMoviesByGenreVariables>> execute() {
    return ref().execute();
  }

  QueryRef<GetMoviesByGenreData, GetMoviesByGenreVariables> ref() {
    GetMoviesByGenreVariables vars= GetMoviesByGenreVariables(genre: genre,);
    return _dataConnect.query("GetMoviesByGenre", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class GetMoviesByGenreMovies {
  final String id;
  final String title;
  final int year;
  final String? summary;
  GetMoviesByGenreMovies.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  title = nativeFromJson<String>(json['title']),
  year = nativeFromJson<int>(json['year']),
  summary = json['summary'] == null ? null : nativeFromJson<String>(json['summary']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetMoviesByGenreMovies otherTyped = other as GetMoviesByGenreMovies;
    return id == otherTyped.id && 
    title == otherTyped.title && 
    year == otherTyped.year && 
    summary == otherTyped.summary;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, title.hashCode, year.hashCode, summary.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['title'] = nativeToJson<String>(title);
    json['year'] = nativeToJson<int>(year);
    if (summary != null) {
      json['summary'] = nativeToJson<String?>(summary);
    }
    return json;
  }

  GetMoviesByGenreMovies({
    required this.id,
    required this.title,
    required this.year,
    this.summary,
  });
}

@immutable
class GetMoviesByGenreData {
  final List<GetMoviesByGenreMovies> movies;
  GetMoviesByGenreData.fromJson(dynamic json):
  
  movies = (json['movies'] as List<dynamic>)
        .map((e) => GetMoviesByGenreMovies.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetMoviesByGenreData otherTyped = other as GetMoviesByGenreData;
    return movies == otherTyped.movies;
    
  }
  @override
  int get hashCode => movies.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['movies'] = movies.map((e) => e.toJson()).toList();
    return json;
  }

  GetMoviesByGenreData({
    required this.movies,
  });
}

@immutable
class GetMoviesByGenreVariables {
  final String genre;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  GetMoviesByGenreVariables.fromJson(Map<String, dynamic> json):
  
  genre = nativeFromJson<String>(json['genre']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetMoviesByGenreVariables otherTyped = other as GetMoviesByGenreVariables;
    return genre == otherTyped.genre;
    
  }
  @override
  int get hashCode => genre.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['genre'] = nativeToJson<String>(genre);
    return json;
  }

  GetMoviesByGenreVariables({
    required this.genre,
  });
}

