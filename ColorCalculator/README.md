[![Swift 6.1](https://img.shields.io/badge/Swift-6.1-green.svg)](https://swift.org) [![iOS18.5](https://img.shields.io/badge/iOS-18.5-green)](https://developer.apple.com)

# Description
This project allows users to input a hex color and retrieves its red, green, blue, and opacity (alpha) values. It also adjusts the background color to match the current hex if possible, sets the foreground color to either white or black based on the hex, and displays the color name if available. If a color cannot be derived from the currently entered hex value, the background defaults to white 
The project primarily demonstrates how to write unit tests for Combine-based code.

# How to Use the Project
The project was test on an iPhone and an iPad.

# Source Code
To better navigate the project, here is a list of all the source code files, together with a quick description.

## AppEntry

### `ColorCalculatorApp.swift`
It will bind an observable object (CCViewModel) to the view's hierarchy.

## View Model

### `CCViewModel.swift`
This class consists of two main parts:
* **Part 1**: Provides the `process(_:)` function to update the hex value when the user triggers the button.When receiving input, it has four types of operations: 
    * **all-clear**: Clears the hex value to "#"
    * **backspace**: Removes the last character, ensuring the hex value length stays above 1
    * **vaild input**: Appends valid characters when the hex value length is less than 9.
    * **default**: Ignores other invalid inputs.
* **Part 2**: Provides the configure() function as an initialization-phase setup method. It establishes reactive state bindings, shares the subscription stream of hexText, builds automatic associations between hexText and the name, color, rgbaText states, and enables multi-state synchronized updates when hexText changes.

## SwiftUI Views

### `ContentView.swift`
This is the top of the hierarchy, and the main view of the project. It assembles everything together. It uses `onGeometryChange(for:of:action:)` to obtain the view's width and provides it to the subviews.

### `ColorName.swift`
It presents the `englishName` and `chineseName` values of the `CCViewModel` object.

### `ColorValue.swift`
Based on the cases in the `DisplayType` enumeration, it displays either the `hexText` or `rgbaText` value from the `CCViewModel` object.

### `CCButton.swift`
It work as a individual button with specified label and action. This component takes a text string to display and triggers the `process(_:)` method of `CCViewModel` when tapped.

### `CCButtonRow.swift`
It loads three buttons from the `CCViewModel` object's `buttonTextValues` value and arranges them horizontally using HStack.

### `CCButtonRows.swift`
It dynamically generates rows of buttons based on the number of the `buttonTextValues` value in `CCViewModel`, using ForEach to iterate through the rows and instantiate `CCButtonRow` for each.

## Utilities

### `AppConstants.swift`
Standardized string values are provided for the "all-clear" (AC) and "backspace" (⌫) buttons, facilitating unified management of button display text in the `buttonTextValues` property of `CCViewModel` and its use in the `process(_:)` method.

### `ColorName.swift`
Provides Chinese and English names corresponding to multiple hex colors.

### `Color+Extensions.swift`
Provides multiple functions for standardizing user-input hex color strings, converting hex colors to RGBA format, retrieving transparency and brightness information, and initializing with RGBA color values.

### `Text+Extensions.swift`
Provides a unified text style configuration for the Text component used in both `ColorValueView` and `ColorNameView`.

## Tests

### `ColorCalculatorTests.swift`
Using `$hexText`, `$englishName`, `$chineseName`, `$rgbaText` publishers, test the usage of the `configuration()` and `process(_:)` functions in `CCViewModel`.