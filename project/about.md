# About Personal Finance Tracker

A comprehensive Flutter application designed to help users take control of their finances through tracking, visualization, and community collaboration.

## Project Overview

The **Personal Finance Tracker** is a mobile application that combines individual financial management with a shared community hub. It allows users to monitor their income and expenses, set financial goals via a wishlist, and collaborate with others in groups for shared financial tracking.

## Key Features

### 📊 Financial Dashboard
- **Overview:** Instant view of total balance, total income, and total expenses.
- **Visualizations:** Interactive charts (using `fl_chart`) showing monthly income and expense trends.
- **Transaction History:** A searchable and filterable list of all financial activities.

### 💸 Transaction Management
- **Recording:** Easily log income and expenses with categories, amounts, and dates.
- **Categorization:** Organize spending to understand where money is going.
- **Operations:** Full CRUD (Create, Read, Update, Delete) support for all transactions.

### 👥 Shared Community Hub (Groups)
- **Collaboration:** Create or join groups to manage shared expenses (e.g., household bills, trip expenses).
- **Transparency:** See contributions and spending from all group members.
- **Management:** Group creators can manage members and group details.

### 🎁 Wishlist Management
- **Goal Setting:** Add items you want to purchase in the future.
- **Tracking:** Monitor the cost of wishlist items.
- **Completion:** Mark items as purchased, which can optionally be converted into transactions.

### 🎨 Personalization & UI
- **Theme Support:** Toggle between Light and Dark modes.
- **Custom Backgrounds:** Choose between topological map designs or custom images to personalize the app's look and feel.
- **Responsive Design:** A modern, clean interface built with Flutter's Material Design.

### 🔒 Security & Backend
- **Authentication:** Secure user sign-up and login powered by **Supabase**.
- **Data Persistence:** Real-time data synchronization and storage using Supabase's PostgreSQL database.

## Technical Stack

- **Framework:** [Flutter](https://flutter.dev/) (Dart)
- **Backend-as-a-Service:** [Supabase](https://supabase.com/) (Auth, Database)
- **State Management:** [Provider](https://pub.dev/packages/provider)
- **Charts:** [fl_chart](https://pub.dev/packages/fl_chart)
- **Local Storage:** `shared_preferences`
- **Other Tools:** `flutter_dotenv` for environment management, `intl` for localization/formatting.

## Project Structure

- `lib/models/`: Data structures for Users, Transactions, Groups, and Wishlist items.
- `lib/screens/`: UI implementation for all main application views.
- `lib/services/`: Logic for interacting with Supabase (Auth and Database).
- `lib/providers/`: State management logic for theming and data flow.
- `lib/widgets/`: Reusable UI components.
- `lib/utils/`: Theme definitions and helper functions.
