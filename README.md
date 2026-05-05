# ElectroMart

ElectroMart is a modern B2C e-commerce mobile application built with Flutter. It provides a seamless shopping experience for electronics, featuring a streamlined user interface and robust state management.

## 📱 Features

- **Home Screen:** Discover new products, promotions, and top categories.
- **Categories:** Browse electronics by categories (Smartphones, Laptops & Computers, Cameras, Audio & Accessories).
- **Wishlist:** Save your favorite items for later with real-time updates.
- **Cart System:** Add products to your cart, manage quantities, and proceed to checkout.
- **State Management:** Utilizes `provider` for efficient and scalable state management across the application.
- **Corporate Branding:** Custom UI theme using the brand's official color palette (Navy `#0C1E35` and Orange `#F04E23`).

## 🛠️ Technology Stack

- **Framework:** [Flutter](https://flutter.dev/) (SDK ^3.11.1)
- **Language:** Dart
- **State Management:** Provider (`^6.1.1`)
- **Design System:** Material Design 3

## 🚀 Getting Started

To get a local copy up and running, follow these simple steps.

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed on your machine.
- An IDE such as [Android Studio](https://developer.android.com/studio) or [VS Code](https://code.visualstudio.com/).

### Installation

1. Clone the repository:
   ```sh
   git clone https://github.com/AneesAhshawafi/elctromart.git
   ```
2. Navigate to the project directory:
   ```sh
   cd elctromart
   ```
3. Install dependencies:
   ```sh
   flutter pub get
   ```
4. Run the app on an emulator or a connected device:
   ```sh
   flutter run
   ```

## 📂 Project Structure

- `lib/screens/` - Contains the UI screens (Home, Category, Favorite, Cart).
- `lib/providers/` - Contains the business logic and state managers (`CartProvider`, `FavoriteProvider`).
- `lib/utils/` - Contains centralized utilities like color palettes and themes.
- `assets/` - Contains local image assets categorized by product types.

## 🎨 Design & UI

The application emphasizes a clean, responsive design using high-quality Material icons, avoiding generic emojis. The navigation is handled via a persistent bottom navigation bar for easy access to core app features.
