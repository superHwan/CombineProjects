[![Swift 6.1](https://img.shields.io/badge/Swift-6.1-green.svg)](https://swift.org) [![iOS18.5](https://img.shields.io/badge/iOS-18.5-green)](https://developer.apple.com)

# Description

This project aims to build a Hack News API client that automatically retrieves the latest 10 stories and filter them based on custom keywords. It demonstrates the use of URLSession's data task publisher for making network calls, integrates with Combine for observing KVO-compatible objects, utilizes Foundation frameworks, and persists user-defined keywords using UserDefaults.

# How to Use the Project

The project was test on an iPhone.

# Source Code

To better navigate the project, here is a list of all the source code files, together with a quick description.

## AppEntry

### `HNReaderApp.swift`

It will bind Settings.keywords to ReaderViewModel.filter, supply two observable objects to the view hierarchy, and fetch the latest data upon app launch or view appearance.

## Network

### `HackerNewsAPI.swift`

It mainly provides three methods:

* **story(id:)**: This is used to contact the server and fetch the data about a single story.
* **mergedStories(ids:)**: It will get a story publisher for each of the given story ids and merge them all together.  It reuses `story(id:)` method to fetch multiple stories. (ps: If merging more than 8 streams, use the flattedStories and stories_flatted function)
* **stories()**: This method fetches the list of latest Hacker News stories. It reuses `mergedStories(ids:)` to fetch the list of latest stories.

## Data Model

### `Story.swift`

The type of the value to decode from story data.

### `StoryError.swift`

An enum that defines six custom errors which the `HackerNewsAPI` will throw when handling possible errors in the process of network request, response, decoding and data processing.

## View Model

### `HackNewsViewModel.swift`

This class consists of two main parts:

* **Part 1**: Uses Combine to fetch the Story array from the HackerNewAPI's stories() method, then filters and updates the array based on the `filters` to a new property for `ReaderView`.
* **Part 2**: Provides two types of initializers based on the data source: one for preview purpose with JSON data, and another for production use with network data.

### `FilterKeyword.swift`

`FilterKeyword` is a helper model type that wraps a single keyword to use as a filter for the stories list.

### `Settings.swift`

This class provides a `keywords` publisher for observing keyword changes, and uses `UserDefaults` to save the latest `keywords` and load existing `keywords` during initialization.

## SwiftUI Views

### `ContentView.swift`

This is the top of the hierarchy, and the main view of the project. It assembles everything together. It organizes ReaderView and SettingsView using TabView.

### `ReaderView.swift`

It is a large `VStack`:
with two subviews:

* **Subview 1**: There is a `Text` containing the list of keywords edited by the user.
* **Subview 2**: A `ScrollView` contains a `LazyVStack` that consists of a vertical row of `StoryRowView`s to display `HackerNewsAPI.stories`.

with one presentation modifier:

* **Alert**: The `alert` serves as an indicator for failed Story array fetching.

### `SettingsView.swift`

This view manages the story filter, allowing the user to add, move, and delete keywords.

## Components View

### `AddKeywordView.swift`

This view allows the user to enter a new keyword and tap a button to add it to the list.

### `PostedBy.swift`

This view complies the author and time information by using `currentDate`'s value.

### `StoryRowView.swift`

This view is organized by a VStack containing four subviews that present all the properties of a Story instantce, for used by ReaderView

### `TimeBadge.swift`

The view will show the time when the story was posted.

## Utilities

### `AppConstants.swift`

It saves the constants as basic preview data.

### `StoryService.swift`

This struct provides two static functions that locate JSON files using `Bundle.main.url(forResource:withExtension:)` and decode them to return either a Story or an array of Story.

### `PreviewService.swift`

This enum is used to provide preview data. It
with a static method:

* **loadPreviewStories**: It fetches [Story] data and handles errors.
  with two static computed properties:
* **shared**: a tuple groups together a Settings instance and a HackerNewsAPI instance (with Settings.keywords binding to ReaderViewModel.filter)
* **previewStory**: a Story instance

### `FilterKeywordStorage.swift`

This uses `UserDefaults` to store the list of keywords edited by the user and provides three static function to save, load and clear keywords.

### `JSONFileName.swift`

It includes the JSON file name used as preview data.

## Sample Data

It includes the JSON files.
