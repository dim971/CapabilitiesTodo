# CapabilitiesTodo

A modern iOS/macOS todo list application built with SwiftUI, demonstrating clean architecture, modular package structure, and contemporary Swift development practices.

## Overview

CapabilitiesTodo is a native Apple platform application that showcases a well-structured, modular architecture with clear separation of concerns. The app uses modern Swift concurrency (async/await with @MainActor for thread safety), SwiftUI for the UI layer, and a custom HTTPClient for simulated network requests.

## Architecture

### Design Pattern: Modular Package Architecture with Dependency Injection

The application follows a layered, package-based architecture with clear boundaries and dependency injection:

```
┌─────────────────────────────────────────┐
│         Application Layer               │
│      CapabilitiesTodo (Main App)        │
└─────────────┬───────────────────────────┘
              │
┌─────────────▼───────────────────────────┐
│         Feature Packages                │
│  RootFeature, AuthFeature, TodoFeature  │
│         SettingsFeature                 │
└─────────────┬───────────────────────────┘
              │
┌─────────────▼───────────────────────────┐
│      Services Package                   │
│  HTTPClient, AuthClient, TodoAPI        │
│  AppEnvironment, Router, Keychain       │
└─────────────┬───────────────────────────┘
              │
┌─────────────▼───────────────────────────┐
│         Models Package                  │
│  Todo, User, Token, States, Routes      │
└─────────────────────────────────────────┘
```

### Package Structure

```
Packages/
├── Models/                    # Shared data models and states
│   └── Sources/Models/
│       ├── Todo.swift         # Todo item model
│       ├── User.swift         # User model
│       ├── Token.swift        # Authentication token
│       ├── TodoState.swift    # Todo feature state
│       └── RootState.swift    # Root application state
│
├── Services/                  # Core services and networking
│   └── Sources/Services/
│       ├── HTTPClient.swift   # HTTP client with fake network simulation
│       ├── AuthClient.swift   # Authentication service
│       ├── TodoAPI.swift      # Todo CRUD operations
│       ├── AppEnvironment.swift  # Dependency injection container
│       ├── Router.swift       # Navigation management
│       ├── KeychainStore.swift   # Secure token storage
│       └── Helpers.swift      # Utility functions
│
├── AuthFeature/               # Authentication features
│   └── Sources/AuthFeature/
│       ├── SignIn/
│       │   ├── SignInView.swift    # Sign-in screen
│       │   ├── SignInLogic.swift   # Sign-in business logic
│       │   └── SignInState.swift   # Sign-in state
│       ├── SignUp/
│       │   ├── SignUpView.swift    # Sign-up screen
│       │   ├── SignUpLogic.swift   # Sign-up business logic
│       │   └── SignUpState.swift   # Sign-up state
│       └── AuthRouter.swift   # Auth-specific navigation
│
├── TodoFeature/               # Todo management features
│   └── Sources/TodoFeature/
│       ├── TodoView.swift     # Todo list view
│       ├── TodoLogic.swift    # Todo business logic
│       └── TodoRouter.swift   # Todo-specific navigation
│
├── SettingsFeature/           # Settings and logout
│   └── Sources/SettingsFeature/
│       ├── SettingsView.swift # Settings screen
│       └── SettingsLogic.swift # Settings business logic
│
└── RootFeature/               # Root navigation and app startup
    └── Sources/RootFeature/
        ├── RootView.swift     # Root view controller
        └── RootLogic.swift    # App initialization logic
```

## Core Components

### 1. **HTTPClient** (`Services/HTTPClient.swift`)

A fake HTTP client that simulates network requests without URLSession, perfect for example/demo projects.

**Features:**
- Request/Response types with proper HTTP semantics
- HTTP methods: GET, POST, PUT, DELETE
- JSON encoding/decoding helpers
- Simulated network delays (150-300ms based on method)
- Route-based request handling
- Thread-safe with `Sendable` conformance

**Example Usage:**
```swift
let client = HTTPClient.fake
let response = try await client.post(path: "auth/login", json: loginData)
let token = try response.decode([String: String].self)
```

### 2. **AuthClient** (`Services/AuthClient.swift`)

Authentication service using method-based architecture.

**Methods:**
- `login(email:password:)` - Authenticate user
- `signUp(email:password:name:)` - Create new account
- `fetchMe(token:)` - Get current user info

**Implementation:**
```swift
public struct AuthClient: Sendable {
    private let httpClient: HTTPClient

    public func login(email: String, password: String) async throws -> Token {
        let response = try await httpClient.post(path: "auth/login", json: body)
        // Process response...
    }
}
```

### 3. **TodoAPI** (`Services/TodoAPI.swift`)

Todo CRUD operations using method-based architecture.

**Methods:**
- `load()` - Fetch all todos
- `add(title:)` - Create new todo
- `toggleDone(id:)` - Toggle completion status
- `delete(id:)` - Remove todo

**Thread Safety:**
All API methods use `@MainActor` to ensure state mutations happen on the main thread, preventing race conditions.

### 4. **Dependency Injection** (`Services/AppEnvironment.swift`)

Centralized dependency container following the dependency injection pattern.

```swift
@Observable
public final class AppEnvironment: Sendable {
    public let api: TodoAPI
    public let auth: AuthClient
    public let router: Router
    public let keychain: KeychainStore

    public static let live = AppEnvironment(
        api: .live,
        auth: .live,
        router: Router(),
        keychain: .live
    )
}
```

### 5. **Navigation Management**

**Router** (`Services/Router.swift`):
- `@Observable` class for managing navigation state
- Marked with `@MainActor` for thread-safe main thread execution
- Maintains typed navigation paths
- Methods: `push(_:)`, `pop()`, `popToRoot()`, `reset(to:)`

**Routes**:
- `RootRoute` - App-level routes (login, home)
- `AppRoute` - Todo feature routes
- `AuthRoute` - Auth feature routes (signUp)

### 6. **Feature Modules**

#### **RootFeature**
Manages app initialization and top-level navigation:
- Attempts to restore session from keychain on startup
- Switches between login and home screens
- Handles deep linking and app lifecycle

#### **AuthFeature**
Authentication flows with SignIn and SignUp:
- Email/password authentication
- Form validation
- Token persistence to keychain
- Auto-navigation after successful auth

#### **TodoFeature**
Todo management with optimistic UI updates:
- List view with real-time updates
- Tap-to-toggle completion
- Swipe-to-delete
- Batch operations (mark all as done, clear completed)
- Race condition prevention using `@MainActor`

#### **SettingsFeature**
User settings and logout functionality:
- User profile display
- Logout with keychain cleanup
- Modal presentation

### 7. **Concurrency & Thread Safety**

**Race Condition Prevention:**
```swift
func toggle(id: UUID) -> Action {
    {
        Task { @MainActor in  // Ensures state mutations are serialized
            state.errorMessage = nil
            state.togglingId = id
            defer { state.togglingId = nil }

            // Optimistic update
            if let idx = state.todos.firstIndex(where: { $0.id == id }) {
                state.todos[idx].isDone.toggle()
            }

            // Sync with server
            let updated = try await env.api.toggleDone(id: id)

            // Update from server response
            if let idx = state.todos.firstIndex(where: { $0.id == id }) {
                state.todos[idx].isDone = updated.isDone
            }
        }
    }
}
```

**Key Concurrency Features:**
- `@MainActor` annotations prevent data races
- All Tasks are marked with `@MainActor in` for state mutations
- Sequential execution of concurrent operations in batch actions
- Proper async/await usage throughout

## Key Features

### 1. **Fake Network Layer**
HTTPClient simulates real network requests without URLSession:
- Realistic network delays
- Proper HTTP semantics
- Easy to test and modify
- No external dependencies

### 2. **Modular Package Architecture**
- Clear separation of features
- Reusable packages
- Easy to test in isolation
- Scalable structure

### 3. **Modern Swift Concurrency**
- Fully async/await based architecture
- Thread-safe with `@MainActor` and `Sendable`
- Race condition prevention
- No callbacks or Combine publishers

### 4. **Optimistic UI Updates**
User actions immediately update the UI while synchronizing with the backend asynchronously, providing a smooth user experience.

### 5. **Secure Token Storage**
- Keychain-based token persistence
- Automatic session restoration
- Secure logout with cleanup

### 6. **Comprehensive Error Handling**
- User-friendly error messages
- Try-catch pattern throughout async operations
- Graceful degradation without crashes

### 7. **Type-Safe Navigation**
- Enum-based routes
- SwiftUI NavigationStack integration
- Deep linking support
- Programmatic navigation

## Data Flow

```
User Action (View)
    ↓
Logic method invoked
    ↓
Task { @MainActor in ... } ensures thread safety
    ↓
State updated optimistically
    ↓
Logic accesses env.api/env.auth (via AppEnvironment)
    ↓
HTTPClient processes request
    ↓
Simulated network delay
    ↓
Fake server response
    ↓
State synchronized with "server"
    ↓
UI automatically re-renders
```

## HTTP Request Flow

```
AuthClient.login(email:password:)
    ↓
httpClient.post(path: "auth/login", json: body)
    ↓
HTTPClient.execute(request)
    ↓
Task.sleep(delay) // Simulate network
    ↓
handleFakeRequest(request)
    ↓
Route to handleLogin(request)
    ↓
Validate credentials
    ↓
Return HTTPResponse with token
    ↓
Decode response
    ↓
Return Token to caller
```

## Race Condition Prevention

The app prevents race conditions in batch operations (e.g., "mark all as done") using `@MainActor`:

**Problem:** Multiple concurrent Tasks modifying `state.todos` simultaneously caused lost updates.

**Solution:**
- All Tasks marked with `@MainActor in` to run on main actor
- State mutations are serialized automatically
- Each operation completes before the next begins
- Optimistic updates happen atomically

## Development Principles

This codebase demonstrates:

- **Modular Architecture**: Clear package boundaries
- **Separation of Concerns**: Each layer has well-defined responsibilities
- **Dependency Injection**: Testable, mockable services
- **Type Safety**: Leverages Swift's strong type system
- **Thread Safety**: Proper concurrency with `@MainActor` and `Sendable`
- **Modern Patterns**: Contemporary Swift and SwiftUI best practices
- **No External Dependencies**: Self-contained with fake networking

## Getting Started

1. Open `CapabilitiesTodo.xcodeproj` in Xcode
2. Select your target device/simulator
3. Build and run (⌘R)

**Default Credentials:**
- Email: Any email
- Password: `password` (hardcoded in fake server)

The app uses a simulated HTTPClient with delays to mimic real network conditions. Check `HTTPClient.swift` to adjust delay timings or modify fake server responses.

## Technologies Used

- **UI Framework**: SwiftUI
- **Architecture**: Modular Package Architecture
- **Concurrency**: Swift Concurrency (async/await, @MainActor)
- **Networking**: Custom HTTPClient (fake implementation)
- **State Management**: SwiftUI @State and @Binding
- **Navigation**: SwiftUI NavigationStack with Router pattern
- **Storage**: Keychain for secure token persistence
- **Language**: Swift 5.10+
- **Platform**: iOS 26.1+

## Testing Strategy

The architecture enables comprehensive testing:

- **Unit Tests**: Test logic classes with mock dependencies
- **Integration Tests**: Test feature flows with fake HTTP responses
- **UI Tests**: Test views with mock environment
- **SwiftUI Previews**: Use `.mock` environment for instant feedback

## Requirements

- Xcode 15.0+
- iOS 17.0+ / macOS 14.0+
- Swift 5.10+

## Future Enhancements

Potential additions while maintaining the architecture:

- Real URLSession-based HTTPClient for production
- Local persistence with SwiftData
- Offline mode support
- Push notifications
- Todo categories and tags
- Collaborative features
- Widget support
