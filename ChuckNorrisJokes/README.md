[![Swift 5.1](https://img.shields.io/badge/Swift-5.1-green.svg)](https://swift.org) [![iOS18.5](https://img.shields.io/badge/iOS-18.5-green)](https://developer.apple.com)

# Description

This project fetches random or category-based jokes from the chucknorris.io API. Users can swipe left or right on joke card to bookmark or dismiss content.
It uses Combine fro network requests, and CoreData for persistent local storage, saving and retrieving user's favorite jokes.

# How to Use the Project

The project has been tested on iPhone and iPad. The specified view size is calculated dynamically and adapt automatically to different screen dimensions.

# Source Code

To better navigate the project, here is a list of all the source code files, together with a quick description.

## AppEntry

### `ChuckNorrisJokesApp.swift`

It binds the state object (CNJViewModel) to the view hierarchy, and injects the managed object context of the Core Data stack instance into the app's environment.

## View Model

### `CNJViewModel.swift`

This class includes three main parts:

* **Part 1**: Fetch Chuck Norris Jokes
  Provides the `fetchJoke()` function to subscribe to the pulisher from `ChuckNorrisJokesAPI`. It receives Joke data streams, and stores the obtained data or the possible `JokeError` failure through internal properties.
* **Part 2**: Process the specified Category
  It has two types of operations:
  * **Confirm**: Records the category (0-all) selected by the user, processes it when clicking the Confirm button, and pass it to `ChuckNorrisJokesAPI` to retrieve a random chuck norris joke from a given category.
  * **Clear**: Restores to unrestricted category.
* **Part 3**: Respond to the drag gesture
  The `updateCardBackground(_:)` method updates `background` based on the position of the joke card view - aka, its translation. 
  The `updateEndState(_:)` method to determine whether or not the user liked the joke.

## Data Model

### `Category.swift`

An enum that defines all the available categories for retrieving jokes from the chucknorris.io API.

### `Joke.swift`

A model struct used to decode JSON response objects from the chucknorris.io API.

### `JokeError.swift`

An enum that defines four custom errors thrown by `ChuckNorrisJokesAPI` during the network request, response, decoding and data processing.

### `CoreDataStack.swift`

A singleton class that defines an observable class to encapsulate all Core Data-related functionality, providing both global and preview modes.

### `JokeEntity+CoreDataClass.swift`

A manually implemented Core Data class and properties (with Codegen set to Manual/None in the model inspector).
This class includes four main parts:

* **Part 1**: Defines the `categories` attribute type to `[String]`.
* **Part 2**: Unwraps and safely provides `JokeEntity` attributes for use in SwiftUI views.
* **Part 3**: Provides sample data for SwiftUI previews.
* **Part 4**: The `save(joke:context:)` method checks for the existing jokes before saving.

### `JokeDataModel.xcdatamodeld`

The data model file that defines the structure of this app's objects.

## Network

### `ChuckNorrisJokesAPI.swift`

It provides the `joke(_:)` method, which will contact the server using the EndPoint type to get the correct endpoint URL and will fetch the data about a single joke. This method will return a `AnyPublisher` to which API consumer will subscribe and get either a valid and parsed Joke or a failure.

## SwiftUI Views

### `ContentView.swift`

This is the top of the hierarchy, the ContentView just creates the JokeView.

### `JokeView.swift`

It organizes JokeHomeView and SavedJokesView using TabView.

### `JokeHomeView.swift`

It organizes JokeCardPageView and CategoriesView, using a custom top button bar to switch between two views, backed by TabView.

### `SavedJokesView.swift`

It uses a list to display the saved jokes. Moreover, the user can search and delete existing jokes.

### `JokeCardPageView.swift`

It consists of a `ZStack` that contains:

* **JokeCardView**: It includes two main parts:
  * **Drag Gesture**: Provides visual indicators (`background`, `rotationEffect`, `offset`) to represent different drag states.
  * **Appear**: Uses a spring animation on `opacity` and `offset` to create a top-down presentation effect.
* **Loading View (Circle)**: Shown when fetching a new chuck joke, displaying a rotating circle indicator. Its visibility is controlled by `opacity`.
* **State View (Image)**: It will present together with the Loading View. It shows different image to indicate whether the user liked or disliked a joke.
  It has three main methods:
* **Update**: During the drag gesture's value changes, the `handleBackground()` and `updateDragEndState(_:)` pass through the card's translation obtained by the view based on user interaction with the joke card view.
* **Handle**: The `handle()` method perform when the drag gesture ends. If the gesture ends in an .undecided state, it resets the position and background of the joke card view. Otherwise, if the gesture ends in a decided state (.liked or .unliked), it saves the joke (if liked), then it determines the new offset for the joke card view based on the state, and temporarily hide the joke card view, last call `reset()`.
* **Reset**: The `reset()` hides and then moves the joke card view back to its original position, tells the view model to fetch a new joke, and then show the joke card view.

### `JokeCardView.swift`

Displays the joke's `value` and `categoryString` using a `VStack` containing `Text` and `CardLabelView`.

### `CardLabelView.swift`

A decorative view that displays the category of the current joke.

### `CategoryView.swift`

A button-based view that represents a single `Category` case. It updates the view model when the user selects a category.

### `CategoriesView.swift`

Displays all `Category` cases using `CategoryView`, and provides Confirm and Clear buttons that call corresponding methods in the view model.

## Utilities

### `AppConstants.swift`

Stores preview joke data and defines the maximum size of the joke card view.

### `Collection+Extensions.swift`

Provides the `deleteJoke(at:in:)` method to make deleting easier. It deletes objects at the passed-in indices using the passed-in view context, then iterates over the indices and call delete(_:) on view context, passing each element of self, last safely saves the context.

### `JokeService`

This struct provides two static functions that locate JSON files using `Bundle.main.url(forResource:withExtension:)` and decode them to return either a Joke or an array of Joke.

## Tests

### `ChuckNorrisJokesTests.swift`

Tests the methods in `JokeService` and `CNJViewModel`.