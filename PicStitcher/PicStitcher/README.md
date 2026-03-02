[![Swift 6.1](https://img.shields.io/badge/Swift-6.1-green.svg)](https://swift.org) [![iOS 18.6](https://img.shields.io/badge/iOS-18.6-green)](https://developer.apple.com)

# Description

This project is used to stitching images within Photos, which using Combine publishers in tandem with system frameworks like Photos.

# How to Use the Project

The project was test on an iPhone.

# Source Code

To better navigate the project, here is a list of all the source code files, together with a quick description.

## AppEntry

### `PicStitcherApp.swift`

Supplies an observable object to a view’s hierarchy.

## SwiftUI Views

### `ContentView.swift`

This is the top of the hierarchy, and the main view of the project. It assembles everything together. It is a large `ZStack`:
with five subviews:

* **Subview 1**: There is a `HStack` containing the header (title + a button to add photo).
* **Subview 2**: An `Image` is used to show the stitched effect.
* **Subview 3**: There is a `Toggle` for modifying the stitching style.
* **Subview 4/5**: Here are two `Button`s, one for clearing the selected photos and the other for saving the stitched photo.

with three presentation modifiers:

* **Alert 1**: The `alert` as an indicator of successfully saved photo.
* **Alert 2**: The `alert` serves as an indicator for failed image saving.
* **Sheet 1**: The `sheet` presents the `PhotosView` that allows users to select and add photos from their photo library.

with three other modifiers used to add an action to perform when the `ContentView` detects the given content emitted by the given publisher.

with one method used to update the status of three `Button`s.

### `PhotosView.swift`

It presents photos based on the app's authorization to access the user's photo library. If authorized, user can select the photo. Otherwise, it will display an `alert` to prompt the user to grant the app permission to access the photo library.

## Model

### `PicStitcherViewModel.swift`

`PicStitcherViewModel` receives photo selected in `PhotosView`, processes each photo through scaling and stitching operations, and outputs a single combined image for `ContentView`

## Utilities

### `AppConstants.swift`

It saves the constants used in the project.

### `PhotoWriter.swift`

It's used to save the stitched photo to disk. To achieve this, it will use the callback-based Photos API to do the saving and use a Combine Future to allow other types to subscribe to the operation result.

### `ScreenSize.swift`

It replaces `UIScreen.main.bounds` to obtain screen size without using custom environment keys and values.

### `EnvironmentValues+Extensions.swift`

Create custom environment keys and values to retrieve the available size and width information from the `ContentView`.

### `PHPhotoLibrary+Extensions.swift`

`PicStitcherViewModel` subscribes to the property it provides to receive the authorization status of the photo library. It provides two attributes for different purposes:

* **Type 1**: They will cache the user's permission status, and it cannot respond to real-time updates of permissions.
* **Type 2**: This will receive the notification of `UIApplication.willEnterForegroundNotification` to respond to real-time updates of permissions.

### `UIImage+Extensions.swift`

It processes each photo by scaling-eight proportionally or non-proportionally based on user preferences set in `ContentView`, then it stitches the scaled photos into a single photo.
This will scale the photo at equal/unequal ratios based on the user's selection in `ContentView`, and then stitch the photos.
