library dataconnect_generated;
import 'package:firebase_data_connect/firebase_data_connect.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';

part 'add_movie_to_movie_list.dart';

part 'get_public_movie_lists.dart';

part 'create_user_with_display_name.dart';

part 'get_movies_by_genre.dart';







class ExampleConnector {
  
  
  AddMovieToMovieListVariablesBuilder addMovieToMovieList ({required String movieListId, required String movieId, required int position, }) {
    return AddMovieToMovieListVariablesBuilder(dataConnect, movieListId: movieListId,movieId: movieId,position: position,);
  }
  
  
  GetPublicMovieListsVariablesBuilder getPublicMovieLists () {
    return GetPublicMovieListsVariablesBuilder(dataConnect, );
  }
  
  
  CreateUserWithDisplayNameVariablesBuilder createUserWithDisplayName ({required String displayName, }) {
    return CreateUserWithDisplayNameVariablesBuilder(dataConnect, displayName: displayName,);
  }
  
  
  GetMoviesByGenreVariablesBuilder getMoviesByGenre ({required String genre, }) {
    return GetMoviesByGenreVariablesBuilder(dataConnect, genre: genre,);
  }
  

  static ConnectorConfig connectorConfig = ConnectorConfig(
    'us-east4',
    'example',
    'datingtp',
  );

  ExampleConnector({required this.dataConnect});
  static ExampleConnector get instance {
    return ExampleConnector(
        dataConnect: FirebaseDataConnect.instanceFor(
            connectorConfig: connectorConfig,
            sdkType: CallerSDKType.generated));
  }

  FirebaseDataConnect dataConnect;
}
