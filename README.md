# Altrone Ecommerce

A Flutter-based e-commerce application developed as part of the Flutter Developer assignment.

The application allows users to browse products, view product details, manage their shopping cart, and complete the checkout process.

## Features

- **Product Listing:** Fetch and display products from the Fake Store API.
- **Product Details:** View individual product information, including images, descriptions, prices, and ratings.
- **Cart Management:** Add and remove products, update quantities, and view the cart total.
- **Checkout:** Enter customer details with form validation.
- **Order Confirmation:** Display order confirmation after successful checkout.
- **State Management:** Provider for managing application state.
- **API Integration:** Dio for handling REST API requests.
- **Error Handling:** Handles API errors, network failures, loading states, and image loading errors.

## Tech Stack

| Technology     | Purpose                                |
| -------------- | -------------------------------------- |
| Flutter        | Cross-platform application development |
| Dart           | Programming language                   |
| Provider       | State management                       |
| Dio            | HTTP client and API integration        |
| Fake Store API | Product data source                    |
| Flutter Test   | Unit and widget testing                |

## Project Structure

```text
lib/
├── core/
│   └── network/
│       └── api_client.dart
│
├── features/
│   ├── products/
│   │   ├── data/
│   │   │   ├── product_model.dart
│   │   │   └── product_repository.dart
│   │   └── presentation/
│   │       ├── products_provider.dart
│   │       ├── product_list_screen.dart
│   │       ├── product_details_screen.dart
│   │       └── widgets/
│   │           └── product_card.dart
│   │
│   ├── cart/
│   │   ├── cart_provider.dart
│   │   └── presentation/
│   │       └── cart_screen.dart
│   │
│   └── checkout/
│       ├── data/
│       │   └── order.dart
│       └── presentation/
│           ├── checkout_screen.dart
│           └── order_confirmation_screen.dart
│
├── app.dart
└── main.dart

test/
└── Application and feature tests
```

## API Integration

The application uses the Fake Store API to retrieve product information.

**Base URL:**
`https://fakestoreapi.com`

**Endpoint:**

- `GET /products` – Fetches the list of available products.

Dio is used as the HTTP client, with centralized API configuration and timeout handling.

The API client converts Dio exceptions into application-level exceptions for consistent error handling.

## Prerequisites

Before running the application, ensure you have:

- Flutter SDK installed.
- Dart SDK (included with Flutter).
- Android Studio or VS Code.
- Android emulator or a physical Android device.

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/PreetJaisinghaniDev/altrone_ecommerce.git
```

### 2. Navigate to the project directory

```bash
cd altrone_ecommerce
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Run the application

```bash
flutter run
```

## Running Tests

Execute the following command to run the test suite:

```bash
flutter test
```

To check code quality and identify potential issues:

```bash
flutter analyze
```

## Building APK

To generate a release APK:

```bash
flutter build apk --release
```

The generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Submission Deliverables

- GitHub repository containing the complete source code.
- Android release APK.
- README containing project overview and setup instructions.
