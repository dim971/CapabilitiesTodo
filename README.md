# CapabilitiesTodo

A modern iOS/macOS todo list application built with SwiftUI, demonstrating clean architecture and contemporary Swift development practices.

## Overview

CapabilitiesTodo is a native Apple platform application that showcases a well-structured, service-oriented architecture with clear separation of concerns. The app uses modern Swift concurrency (async/await) and SwiftUI's @Observable macro for reactive state management.

## Architecture

### Design Pattern: Service-Oriented with MVVM-like Structure

The application follows a layered architecture with clear boundaries and dependency injection:

```
┌─────────────────────────────────────────┐
│         View Layer (SwiftUI)            │
│   TodoView.swift, AddTodoView.swift     │
└─────────────┬───────────────────────────┘
              │
┌─────────────▼───────────────────────────┐
│       Business Logic Layer              │
│          TodoLogic.swift                │
└─────────────┬───────────────────────────┘
              │
┌─────────────▼───────────────────────────┐
│      Dependency Injection               │
│       AppEnvironment.swift              │
└─────────────┬───────────────────────────┘
              │
┌─────────────▼───────────────────────────┐
│         State Management                │
│          TodoState.swift                │
└─────────────────────────────────────────┘
              │
┌─────────────▼───────────────────────────┐
│          API/Service Layer              │
│           TodoAPI.swift                 │
└─────────────────────────────────────────┘
              │
┌─────────────▼───────────────────────────┐
│           Data Models                   │
│            Todo.swift                   │
└─────────────────────────────────────────┘
```

### Core Components

#### 1. **Data Models** (`Todo.swift`)
- `Todo`: Lightweight data structure representing a todo item
- Conforms to `Identifiable`, `Equatable`, and `Sendable` protocols
- Properties: `id` (UUID), `title` (String), `isDone` (Bool)

#### 2. **State Management** (`TodoState.swift`)
- Uses Swift's `@Observable` macro (iOS 17+) for reactive state
- Centralized application state containing:
  - `todos`: Array of todo items
  - `newTitle`: Input field state
  - `isLoading`: Loading indicator state
  - `errorMessage`: Error handling state

#### 3. **Dependency Injection** (`AppEnvironment.swift`)
- Centralized dependency container following the dependency injection pattern
- `Sendable` struct for thread-safe dependency sharing across concurrency boundaries
- Contains all service dependencies (currently `TodoAPI`)
- Provides two static instances:
  - `live`: Production environment with real API implementation
  - `mock`: Testing/preview environment with mock API
- Passed via constructor injection to views and logic layers
- Eliminates tight coupling and enables easy testing and mocking

#### 4. **Business Logic** (`TodoLogic.swift`)
- Handles all business operations and orchestrates state changes
- Implements optimistic UI updates for better UX
- Key methods:
  - `onAppear()`: Loads initial todo list
  - `addTodo()`: Creates new todo items
  - `toggle(id:)`: Toggles completion status
  - `delete(id:)`: Removes todo items
- Uses async/await for all API interactions
- Includes proper error handling with user-friendly messages

#### 5. **API Layer** (`TodoAPI.swift`)
- Protocol-based API interface with two implementations:
  - **Live**: Simulates network calls with realistic delays
  - **Mock**: Instant returns for previews and testing
- All methods are async and throwing
- Conforms to `Sendable` for thread safety

#### 6. **View Layer**
- **TodoView** (`TodoView.swift`): Main view displaying the todo list
  - List view with tap-to-toggle functionality
  - Swipe-to-delete gestures
  - Toolbar button to present AddTodoView
  - Loading indicators and error message display
- **AddTodoView** (`AddTodoView.swift`): Dedicated view for creating new todos
  - Presented as a modal sheet
  - TextField for todo title input
  - Cancel and Add buttons in navigation toolbar
  - Form validation with disabled state
- Both views receive `AppEnvironment` via constructor injection
- Built with SwiftUI's declarative syntax
- Reactive UI that automatically updates when state changes

#### 7. **Utilities** (`Helpers.swift`)
- Functional composition helpers for cleaner code
- Functions: `compose`, `when`, `withLoading`, `withLogging`

## Project Structure

```
CapabilitiesTodo/
├── CapabilitiesTodoApp.swift      # App entry point
├── TodoView.swift                 # Main todo list view
├── AddTodoView.swift              # Add todo modal view
├── TodoState.swift                # Application state
├── Todo.swift                     # Data model
├── TodoLogic.swift                # Business logic
├── AppEnvironment.swift           # Dependency injection container
├── TodoAPI.swift                  # API/Service layer
├── Helpers.swift                  # Utility functions
└── Assets.xcassets/               # App resources
```

## Key Features

### 1. Optimistic UI Updates
User actions immediately update the UI while synchronizing with the backend asynchronously, providing a smooth user experience.

### 2. Modern Swift Concurrency
- Fully async/await based architecture
- No callbacks or Combine publishers
- Thread-safe with `Sendable` protocol compliance

### 3. Dependency Injection with AppEnvironment
- Centralized dependency container pattern
- `AppEnvironment` passed via constructor injection to all views and logic
- Easy to swap between live and mock implementations
- Thread-safe with `Sendable` conformance
- Enables comprehensive testing and SwiftUI previews
- Scalable pattern for adding new dependencies

### 4. Input Validation
- Real-time validation prevents invalid submissions
- Button states reflect input validity
- Automatic whitespace trimming

### 5. Comprehensive Error Handling
- User-friendly error messages
- Try-catch pattern throughout async operations
- Graceful degradation without crashes

### 6. Loading States
- Visual feedback during async operations
- Proper state sequencing with `defer` blocks
- Prevents race conditions

## Technologies Used

- **UI Framework**: SwiftUI
- **State Management**: @Observable macro (iOS 17+)
- **Concurrency**: Swift Concurrency (async/await)
- **Language**: Swift 5.10+
- **Platform**: iOS/macOS

## Data Flow

```
User Action (TodoView/AddTodoView)
    ↓
TodoLogic method invoked
    ↓
State updated optimistically
    ↓
TodoLogic accesses env.api (via AppEnvironment)
    ↓
Async API call initiated
    ↓
Response received
    ↓
State synchronized with server
    ↓
UI automatically re-renders
```

## Dependency Injection Flow

```
App Entry Point
    ↓
AppEnvironment.live created
    ↓
Passed to TodoView(env: .live)
    ↓
TodoView creates TodoLogic(env: env)
    ↓
TodoView presents AddTodoView(env: env)
    ↓
AddTodoView creates TodoLogic(env: env)
    ↓
All logic accesses dependencies via env
```

## Development Principles

This codebase demonstrates:

- **Separation of Concerns**: Clear boundaries between layers
- **Single Responsibility**: Each component has one well-defined purpose
- **Type Safety**: Leverages Swift's strong type system
- **Testability**: Mockable dependencies and injectable services
- **Modern Patterns**: Contemporary Swift and SwiftUI best practices
- **Functional Approach**: Composition over inheritance where appropriate

## Getting Started

1. Open `CapabilitiesTodo.xcodeproj` in Xcode
2. Select your target device/simulator
3. Build and run (⌘R)

The app uses a simulated API with delays to mimic real network conditions. Check `TodoAPI.swift` to adjust delay timings or switch to the mock implementation for instant responses.

## Requirements

- Xcode 15.0+
- iOS 17.0+ / macOS 14.0+
- Swift 5.10+
