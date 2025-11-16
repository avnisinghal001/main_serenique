# 🔥 Grounding Techniques Firebase Integration

## Overview
Complete Firebase Firestore integration for storing grounding technique exercise data per user.

## 📦 New File Created
**`lib/services/grounding_service.dart`** - Firebase service for grounding techniques

## 🗄️ Firestore Structure

### Collections

#### 1. **Global Collection**: `groundingTechniques`
Stores all exercises across all users for analytics.

#### 2. **User Subcollection**: `users/{userId}/groundingTechniques`
Stores each user's personal exercise history.

### Document Schema

```json
{
  "userId": "string",
  "techniqueUsed": "5-4-3-2-1 Method | Texture Focus | Mental Grounding",
  "userInputs": {
    // Different structure based on technique type
  },
  "timestamp": "Firestore ServerTimestamp",
  "completed": "boolean",
  "duration": "number (seconds)",
  "exerciseDate": "ISO 8601 string",
  "deviceType": "mobile | web"
}
```

## 📊 User Inputs Per Technique

### 5-4-3-2-1 Method
```json
"userInputs": {
  "see": ["item1", "item2", "item3", "item4", "item5"],
  "feel": ["item1", "item2", "item3", "item4"],
  "hear": ["item1", "item2", "item3"],
  "smell": ["item1", "item2"],
  "taste": ["item1"],
  "totalInputs": 15
}
```

### Texture Focus
```json
"userInputs": {
  "description": "Detailed texture description...",
  "wordCount": 45,
  "charCount": 256
}
```

### Mental Grounding
```json
"userInputs": {
  "lastPrompt": "Name 5 blue things around you 💙",
  "promptsViewed": 3
}
```

## 🎯 Key Features

### ✅ Automatic Tracking
- **Exercise Duration**: Automatically calculated from start to save
- **Completion Status**: Intelligently determined based on input completeness
- **Timestamp**: Server-side timestamp for accurate tracking
- **User Association**: Linked to authenticated user ID

### 📈 Analytics Methods

#### `getUserExerciseHistory()`
Fetches user's last 20 exercises with all details.

#### `getUserExerciseStats()`
Returns comprehensive statistics:
```dart
{
  'totalExercises': 15,
  'completedExercises': 12,
  'totalDurationSeconds': 3600,
  'averageDurationSeconds': 240,
  'techniqueCount': {
    '5-4-3-2-1 Method': 7,
    'Texture Focus': 4,
    'Mental Grounding': 4
  },
  'completionRate': '80.0'
}
```

### 🔐 Security
- Requires user authentication (Firebase Auth)
- User-specific subcollections for data isolation
- Throws exception if user not authenticated

## 🎨 UI Integration

### Exercise Start Tracking
When user opens an exercise:
- `_exerciseStartTime = DateTime.now()`
- `_promptsViewedCount = 0` (for mental grounding)

### Exercise Save Tracking
When user taps "Save Exercise":
1. Calculate duration: `DateTime.now().difference(_exerciseStartTime!).inSeconds`
2. Collect all user inputs
3. Call appropriate service method:
   - `save54321Exercise()`
   - `saveTextureFocusExercise()`
   - `saveMentalGroundingExercise()`
4. Reset form fields
5. Show success message

### Mental Grounding Tracking
- Increments `_promptsViewedCount` each time user shuffles prompts
- Saves total prompts viewed in Firebase

## 🚀 Usage Examples

### Save 5-4-3-2-1 Exercise
```dart
await _groundingService.save54321Exercise(
  sensoryInputs: {
    0: ['sky', 'tree', 'phone', 'lamp', 'cup'],
    1: ['smooth', 'cold', 'soft', 'rough'],
    2: ['music', 'birds', 'wind'],
    3: ['coffee', 'flowers'],
    4: ['mint'],
  },
  duration: 180, // 3 minutes
);
```

### Save Texture Focus Exercise
```dart
await _groundingService.saveTextureFocusExercise(
  textureDescription: 'Smooth wooden surface with slight grain...',
  duration: 120, // 2 minutes
);
```

### Save Mental Grounding Exercise
```dart
await _groundingService.saveMentalGroundingExercise(
  prompt: 'Name 5 blue things around you 💙',
  promptsViewed: 5,
  duration: 90, // 1.5 minutes
);
```

### Get User Statistics
```dart
final stats = await _groundingService.getUserExerciseStats();
print('Total exercises: ${stats['totalExercises']}');
print('Completion rate: ${stats['completionRate']}%');
```

## 📱 Future Enhancements

### Possible Additions to Schema:
- `emotionalStateBefore`: "anxious | stressed | overwhelmed"
- `emotionalStateAfter`: "calm | relaxed | centered"
- `effectivenessRating`: 1-5 stars
- `notes`: "Optional user notes about the exercise"
- `location`: "home | work | outdoor | other"
- `timeOfDay`: "morning | afternoon | evening | night"

### Advanced Analytics:
- Weekly/monthly exercise trends
- Favorite technique identification
- Time-of-day patterns
- Effectiveness tracking over time
- Streak counting (consecutive days)

## 🔧 Error Handling

All service methods include try-catch blocks:
- Logs errors to console
- Re-throws exceptions for UI handling
- Validates user authentication before operations
- Uses `mounted` check before showing snackbars

## 🌐 Data Access

### User-Specific Data
```dart
users/{userId}/groundingTechniques/{exerciseId}
```

### Global Analytics Data
```dart
groundingTechniques/{exerciseId}
```

## ✨ Benefits

1. **Complete Exercise History**: Track all grounding sessions
2. **Progress Monitoring**: See improvement over time
3. **Pattern Recognition**: Identify most helpful techniques
4. **Data-Driven Insights**: Understand usage patterns
5. **Personalization**: Recommend techniques based on history
6. **Accountability**: Visual progress tracking motivates users
7. **Research Data**: Anonymous analytics for app improvement

---

**Status**: ✅ Fully Integrated and Ready for Production
**Last Updated**: October 22, 2025
