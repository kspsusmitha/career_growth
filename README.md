# Career Growth - AI-Powered Career Recommendation System

A comprehensive Flutter application designed to help individuals explore, plan, and achieve long-term career goals through advanced artificial intelligence and machine learning techniques.

## Features

### Core Features

- **AI-Driven Onboarding**: Intelligent questioning system that creates user profiles by analyzing educational background, skills, interests, experience, and career aspirations
- **Personalized Career Path Recommendations**: AI-powered matching of user profiles with industry roles and historical career trajectories
- **Career Growth Prediction**: Machine learning-based predictive models to forecast future career outcomes and role transitions
- **Skill Gap Analysis**: Identifies missing competencies required for targeted roles and recommends prioritized learning steps and resources
- **Interactive Career Tracker Dashboard**: Monitor progress, visualize skill improvement through charts, track milestones, and update achievements
- **Similar People Analysis**: Profile matching and embeddings to connect users with peers who have comparable career journeys
- **AI-Powered Chatbot**: Real-time career guidance, progress clarification, and recommendations
- **Networking & Mentorship**: Connect with peers, share career paths, and seek mentorship within the community

### Additional Features

- **Multi-language Support**: Supports English, Spanish, French, German, and Hindi
- **Offline Access**: Local data caching with seamless cloud synchronization
- **Secure Authentication**: Encrypted data storage and controlled access mechanisms
- **Beautiful UI**: Modern, user-friendly interface with Material Design 3

## Getting Started

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Android Studio / Xcode (for mobile development)
- VS Code / Android Studio (recommended IDE)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd career_growth
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## Project Structure

```
lib/
├── models/          # Data models (User, CareerPath, Skill, etc.)
├── services/        # Business logic services (Auth, Gemini API, Storage, etc.)
├── screens/         # UI screens (Login, Dashboard, Career Paths, etc.)
├── widgets/         # Reusable UI components
├── providers/       # State management (Provider pattern)
└── utils/           # Utilities (Routes, Theme, Constants)

assets/
├── images/          # Image assets
└── animations/      # Animation assets
```

## API Configuration

The app uses Google's Gemini AI API. The API key is configured in `lib/services/gemini_service.dart`:

```dart
static const String _apiKey = 'AIzaSyChcxUCymMoKzf9ckJNJMRgw_oAlTPnYCs';
static const String _modelName = 'gemini-flash-lite-latest';
```

**Note**: In production, store API keys securely using environment variables or secure storage.

## Key Screens

1. **Splash Screen**: Initial loading screen with app branding
2. **Login/Registration**: Secure authentication system
3. **Onboarding**: AI-driven questionnaire to build user profile
4. **Dashboard**: Career progress overview with charts and milestones
5. **Career Paths**: Personalized career recommendations
6. **Skill Gaps**: Analysis of missing skills with learning resources
7. **Chatbot**: AI assistant for career guidance
8. **Networking**: Connect with similar professionals and mentors
9. **Profile**: User profile management

## Dependencies

- `provider`: State management
- `google_generative_ai`: Gemini AI integration
- `shared_preferences`: Local storage
- `sqflite`: Local database
- `fl_chart`: Data visualization
- `connectivity_plus`: Network connectivity
- `crypto`: Password hashing
- `intl`: Internationalization

## Architecture

- **State Management**: Provider pattern
- **Local Storage**: SharedPreferences + SQLite
- **API Integration**: Google Gemini AI
- **UI Framework**: Flutter Material Design 3

## Security

- Password hashing using SHA-256
- Encrypted local data storage
- Secure authentication flow
- API key protection (should be moved to secure storage in production)

## Future Enhancements

- Backend API integration
- Real-time notifications
- Advanced ML models for predictions
- Social features (forums, groups)
- Video call integration for mentorship
- Resume builder
- Job application tracker

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License.

## Support

For support, email support@careergrowth.app or create an issue in the repository.
