# dataconnect_generated SDK

## Installation
```sh
flutter pub get firebase_data_connect
flutterfire configure
```
For more information, see [Flutter for Firebase installation documentation](https://firebase.google.com/docs/data-connect/flutter-sdk#use-core).

## Data Connect instance
Each connector creates a static class, with an instance of the `DataConnect` class that can be used to connect to your Data Connect backend and call operations.

### Connecting to the emulator

```dart
String host = 'localhost'; // or your host name
int port = 9399; // or your port number
ExampleConnector.instance.dataConnect.useDataConnectEmulator(host, port);
```

You can also call queries and mutations by using the connector class.
## Queries

### GetPublicMovieLists
#### Required Arguments
```dart
// No required arguments
ExampleConnector.instance.getPublicMovieLists().execute();
```



#### Return Type
`execute()` returns a `QueryResult<GetPublicMovieListsData, void>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await ExampleConnector.instance.getPublicMovieLists();
GetPublicMovieListsData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
final ref = ExampleConnector.instance.getPublicMovieLists().ref();
ref.execute();

ref.subscribe(...);
```


### GetMoviesByGenre
#### Required Arguments
```dart
String genre = ...;
ExampleConnector.instance.getMoviesByGenre(
  genre: genre,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<GetMoviesByGenreData, GetMoviesByGenreVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await ExampleConnector.instance.getMoviesByGenre(
  genre: genre,
);
GetMoviesByGenreData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String genre = ...;

final ref = ExampleConnector.instance.getMoviesByGenre(
  genre: genre,
).ref();
ref.execute();

ref.subscribe(...);
```

## Mutations

### AddMovieToMovieList
#### Required Arguments
```dart
String movieListId = ...;
String movieId = ...;
int position = ...;
ExampleConnector.instance.addMovieToMovieList(
  movieListId: movieListId,
  movieId: movieId,
  position: position,
).execute();
```

#### Optional Arguments
We return a builder for each query. For AddMovieToMovieList, we created `AddMovieToMovieListBuilder`. For queries and mutations with optional parameters, we return a builder class.
The builder pattern allows Data Connect to distinguish between fields that haven't been set and fields that have been set to null. A field can be set by calling its respective setter method like below:
```dart
class AddMovieToMovieListVariablesBuilder {
  ...
   AddMovieToMovieListVariablesBuilder note(String? t) {
   _note.value = t;
   return this;
  }

  ...
}
ExampleConnector.instance.addMovieToMovieList(
  movieListId: movieListId,
  movieId: movieId,
  position: position,
)
.note(note)
.execute();
```

#### Return Type
`execute()` returns a `OperationResult<AddMovieToMovieListData, AddMovieToMovieListVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await ExampleConnector.instance.addMovieToMovieList(
  movieListId: movieListId,
  movieId: movieId,
  position: position,
);
AddMovieToMovieListData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String movieListId = ...;
String movieId = ...;
int position = ...;

final ref = ExampleConnector.instance.addMovieToMovieList(
  movieListId: movieListId,
  movieId: movieId,
  position: position,
).ref();
ref.execute();
```


### CreateUserWithDisplayName
#### Required Arguments
```dart
String displayName = ...;
ExampleConnector.instance.createUserWithDisplayName(
  displayName: displayName,
).execute();
```

#### Optional Arguments
We return a builder for each query. For CreateUserWithDisplayName, we created `CreateUserWithDisplayNameBuilder`. For queries and mutations with optional parameters, we return a builder class.
The builder pattern allows Data Connect to distinguish between fields that haven't been set and fields that have been set to null. A field can be set by calling its respective setter method like below:
```dart
class CreateUserWithDisplayNameVariablesBuilder {
  ...
   CreateUserWithDisplayNameVariablesBuilder email(String? t) {
   _email.value = t;
   return this;
  }
  CreateUserWithDisplayNameVariablesBuilder photoUrl(String? t) {
   _photoUrl.value = t;
   return this;
  }

  ...
}
ExampleConnector.instance.createUserWithDisplayName(
  displayName: displayName,
)
.email(email)
.photoUrl(photoUrl)
.execute();
```

#### Return Type
`execute()` returns a `OperationResult<CreateUserWithDisplayNameData, CreateUserWithDisplayNameVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await ExampleConnector.instance.createUserWithDisplayName(
  displayName: displayName,
);
CreateUserWithDisplayNameData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String displayName = ...;

final ref = ExampleConnector.instance.createUserWithDisplayName(
  displayName: displayName,
).ref();
ref.execute();
```

