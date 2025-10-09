# 🚶‍♂️ StepStreak

**Transform your daily walks into an unstoppable streak!** StepStreak is a beautiful iOS app that gamifies your step counting journey with streak tracking, milestone rewards, and smart streak savers to keep you motivated every day.

![iOS](https://img.shields.io/badge/iOS-17.0+-blue.svg)
![Swift](https://img.shields.io/badge/Swift-5.0-orange.svg)
![SwiftUI](https://img.shields.io/badge/SwiftUI-4.0-green.svg)
![License](https://img.shields.io/badge/License-MIT-yellow.svg)

## 📱 Screenshots

<!-- Add your app screenshots here -->
<div align="center">
  <img src="screenshots/home-screen-default.png" alt="Home Screen" width="200"/>
  <img src="screenshots/home-screen.png" alt="Home Screen" width="200"/>
  <img src="screenshots/streak-saver.png" alt="Streak Saver" width="200"/>
  <img src="screenshots/health-chart.png" alt="Health Chart" width="200"/>
  <img src="screenshots/settings.png" alt="Settings" width="200"/>
</div>

## ✨ Features

### 🏠 **Home Dashboard**
- **Real-time step tracking** with HealthKit integration
- **Beautiful streak visualization** showing your current streak
- **Daily progress cards** with goal completion status
- **Recent history** showing your last 7 days of activity
- **Pull-to-refresh** for instant data updates

### 🔥 **Streak System**
- **Consecutive day tracking** - build momentum day by day
- **Milestone rewards** - earn streak savers every 5 days
- **Visual streak counter** with motivational design
- **Streak saver system** - never lose your streak on busy days

### 🛡️ **Streak Savers**
- **Automatic earning** - get 1 saver for every 5-day milestone
- **Smart protection** - use savers to count any day as complete
- **Strategic gameplay** - save them for busy or sick days
- **Visual feedback** - see your available savers at a glance

### 📊 **Health Analytics**
- **Weight tracking** with beautiful charts
- **BMI calculation** based on your height and weight
- **Historical data visualization** using Swift Charts
- **Health stats toggle** - hide/show sensitive information

### ⚙️ **Customization**
- **Adjustable step goals** - set your own daily target
- **Personal profile** with height tracking
- **Data export** - export your progress as CSV
- **Privacy controls** - hide health stats if desired

### 🔔 **Smart Notifications**
- **Goal achievement alerts** when you hit your daily target
- **Streak saver earned** notifications for milestones
- **Streak saver used** confirmations
- **Badge management** with automatic clearing

### 📈 **Data Management**
- **Historical data import** from HealthKit
- **Persistent storage** with SwiftData
- **Data export** functionality
- **Complete data reset** option

## 🛠️ Technical Features

- **SwiftUI** - Modern, declarative UI framework
- **SwiftData** - Persistent data storage
- **HealthKit** - Native health data integration
- **Charts** - Beautiful data visualization
- **UserNotifications** - Smart notification system
- **iOS 17.0+** - Latest iOS features and APIs

## 🚀 Getting Started

### Prerequisites
- iOS 17.0 or later
- Xcode 15.0 or later
- HealthKit enabled device

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/ProgrammerAditya36/StepStreak.git
   cd StepStreak
   ```

2. **Open in Xcode**
   ```bash
   open StepStreak.xcodeproj
   ```

3. **Build and Run**
   - Select your target device or simulator
   - Press `Cmd + R` to build and run

### First Launch

1. **Grant Permissions** - Allow HealthKit access for step data
2. **Set Your Goal** - Customize your daily step target
3. **Import History** - Pull in your existing HealthKit data
4. **Start Walking** - Begin building your streak!

## 🎯 How It Works

### Building Your Streak
1. **Walk daily** - Hit your step goal each day
2. **Maintain momentum** - Consecutive days build your streak
3. **Earn rewards** - Get streak savers every 5 days
4. **Stay protected** - Use savers on challenging days

### Streak Saver System
- **Earn**: Every 5-day milestone grants 1 streak saver
- **Use**: Apply a saver to any day to count it as complete
- **Strategy**: Save savers for busy work days or when you're sick
- **Visual**: See your available savers in the top-right corner

### Data Privacy
- **Local storage** - All data stays on your device
- **HealthKit integration** - Secure access to step data
- **Optional export** - Export your data anytime
- **Complete control** - Delete all data if desired

## 📱 App Structure

```
StepStreak/
├── HomeView.swift          # Main dashboard
├── MainTabView.swift       # Tab navigation
├── SettingsView.swift      # Settings and preferences
├── WeightChartView.swift   # Health analytics
├── StreakSaverView.swift   # Streak saver interface
├── StepsCard.swift         # Step progress card
├── StreakCard.swift        # Streak visualization
├── Models.swift            # Data models
├── HealthKitManager.swift  # Health data integration
├── NotificationManager.swift # Notification handling
└── BMIHelper.swift        # BMI calculations
```

## 🎨 Design Philosophy

StepStreak follows Apple's Human Interface Guidelines with:
- **Clean, minimal design** that focuses on your progress
- **Intuitive navigation** with familiar iOS patterns
- **Accessible interface** supporting Dynamic Type and VoiceOver
- **Consistent theming** that adapts to system appearance
- **Smooth animations** that provide delightful feedback

## 🔧 Customization

### Step Goals
- Default: 10,000 steps per day
- Range: 1,000 - 50,000 steps
- Updates: Real-time goal adjustment

### Health Stats
- **Show/Hide** weight and BMI data
- **Privacy first** - sensitive data can be hidden
- **Optional tracking** - only track what you want

### Notifications
- **Goal alerts** - celebrate when you hit your target
- **Milestone rewards** - get notified about streak savers
- **Smart timing** - notifications respect your schedule

## 📊 Data Export

Export your progress data in CSV format:
- **Daily records** - steps, goals, streak status
- **Weight entries** - date and weight data
- **Complete history** - all your tracked data
- **Privacy safe** - export only what you choose

## 🤝 Contributing

We welcome contributions! Here's how you can help:

1. **Fork the repository**
2. **Create a feature branch** (`git checkout -b feature/amazing-feature`)
3. **Commit your changes** (`git commit -m 'Add amazing feature'`)
4. **Push to the branch** (`git push origin feature/amazing-feature`)
5. **Open a Pull Request**

### Development Guidelines
- Follow Swift style guidelines
- Add tests for new features
- Update documentation as needed
- Ensure accessibility compliance

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Apple** for HealthKit and SwiftUI frameworks
- **iOS Community** for inspiration and best practices
- **Health enthusiasts** who provided feedback and suggestions

## 📞 Support

Having issues? Here's how to get help:

- **GitHub Issues** - Report bugs or request features
- **Documentation** - Check the code comments and README
- **Community** - Join discussions in GitHub Discussions

## 🗺️ Roadmap

### Upcoming Features
- [ ] **Widget support** - Track progress from your home screen
- [ ] **Apple Watch app** - Companion watchOS application
- [ ] **Social features** - Share streaks with friends
- [ ] **Achievement badges** - Unlock special milestones
- [ ] **Weekly/monthly views** - Expanded analytics
- [ ] **Custom themes** - Personalize your app experience

### Recent Updates
- ✅ **Streak saver bug fix** - Fixed duplicate saver rewards
- ✅ **Persistent milestone tracking** - Proper reward system
- ✅ **Enhanced notifications** - Better user experience
- ✅ **Data export** - CSV export functionality

---

<div align="center">
  <p><strong>Made with ❤️ for iOS</strong></p>
  <p>Start your step streak journey today!</p>
</div>
