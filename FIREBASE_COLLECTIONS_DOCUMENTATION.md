# Firebase Collections Documentation for Serenique

This document outlines all the Firebase collections and their fields used in the Serenique app for tracking user wellness activities.

## Collections Overview

1. **breathingExercises** - Tracks breathing exercise sessions
2. **groundingTechniques** - Tracks grounding technique sessions
3. **mindfulnessSessions** - Tracks mindfulness meditation sessions
4. **users** - User profiles with subcollections

---

## 1. Breathing Exercises Collection

**Collection Path:** 
- Global: `breathingExercises/`
- User-specific: `users/{userId}/breathingExercises/`

### Fields

| Field Name | Type | Description | Example |
|------------|------|-------------|---------|
| `userId` | String | User's Firebase Auth UID | "abc123xyz456" |
| `technique` | String | Name of breathing technique used | "Box Breathing", "4-7-8 Breathing", "Diaphragmatic", "Pursed-Lip" |
| `beforeMood` | String | User's mood before exercise | "Stressed", "Anxious", "Calm", etc. |
| `afterMood` | String | User's mood after exercise | "Peaceful", "Calm", "Energized", etc. |
| `startTime` | String (ISO 8601) | Session start timestamp | "2025-10-27T14:30:00.000Z" |
| `endTime` | String (ISO 8601) | Session end timestamp | "2025-10-27T14:35:00.000Z" |
| `durationSeconds` | Number | Total session duration in seconds | 300 |
| `durationMinutes` | Number | Total session duration in minutes (decimal) | 5.00 |
| `roundsCompleted` | Number | Number of breathing rounds completed | 5 |
| `totalRounds` | Number | Total rounds planned for session | 5 |
| `completionRate` | String | Percentage of rounds completed | "100.0" |
| `voiceGuidanceEnabled` | Boolean | Whether voice guidance was enabled | true/false |
| `backgroundSound` | String (nullable) | Background sound selected | "Ocean Waves", "Rain", null |
| `pausedTimes` | Number | Number of times user paused session | 2 |
| `completed` | Boolean | Whether session was completed | true/false |
| `timestamp` | Timestamp | Firestore server timestamp | Firestore Timestamp |
| `exerciseDate` | String (ISO 8601) | Date of exercise | "2025-10-27T14:30:00.000Z" |
| `deviceType` | String | Device used for exercise | "mobile", "web" |
| `moodImprovement` | String | Mood change analysis | "Improved", "Declined", "Unchanged" |
| `sessionQuality` | String | Overall session quality rating | "Excellent", "Good", "Fair", "Needs Improvement" |

### Mood Rankings (for moodImprovement calculation)
1. Peaceful (best)
2. Calm
3. Happy
4. Focused
5. Energized
6. Neutral
7. Tired
8. Sad
9. Anxious
10. Stressed
11. Overwhelmed (worst)

### Session Quality Criteria
- **Excellent**: 100% completion, 0 pauses
- **Good**: ≥80% completion, ≤1 pause
- **Fair**: ≥60% completion, ≤3 pauses
- **Needs Improvement**: Below fair criteria

---

## 2. Grounding Techniques Collection

**Collection Path:**
- Global: `groundingTechniques/`
- User-specific: `users/{userId}/groundingTechniques/`

### Fields

| Field Name | Type | Description | Example |
|------------|------|-------------|---------|
| `userId` | String | User's Firebase Auth UID | "abc123xyz456" |
| `techniqueUsed` | String | Name of grounding technique | "5-4-3-2-1 Method", "Texture Focus", "Mental Grounding" |
| `userInputs` | Map | Technique-specific user inputs | See below for structure |
| `timestamp` | Timestamp | Firestore server timestamp | Firestore Timestamp |
| `completed` | Boolean | Whether exercise was completed | true/false |
| `duration` | Number | Total exercise duration in seconds | 180 |
| `durationMinutes` | Number | Total exercise duration in minutes | 3.00 |
| `startTime` | String (ISO 8601) | Session start timestamp | "2025-10-27T14:30:00.000Z" |
| `endTime` | String (ISO 8601) | Session end timestamp | "2025-10-27T14:33:00.000Z" |
| `exerciseDate` | String (ISO 8601) | Date of exercise | "2025-10-27T14:30:00.000Z" |
| `deviceType` | String | Device used | "mobile", "web" |
| `beforeMood` | String | User's mood before exercise | "Stressed", "Anxious", etc. |
| `afterMood` | String | User's mood after exercise | "Calm", "Peaceful", etc. |
| `moodImprovement` | String | Mood change analysis | "Improved", "Declined", "Unchanged" |
| `interruptionsCount` | Number | Number of times interrupted | 0 |
| `environmentType` | String | Where exercise was done | "home", "work", "outdoor", "public", "unknown" |
| `timeOfDay` | String | When exercise was done | "morning", "afternoon", "evening", "night" |
| `stressLevelBefore` | Number (nullable) | Stress level 1-10 before | 8 |
| `stressLevelAfter` | Number (nullable) | Stress level 1-10 after | 4 |
| `stressReduction` | Number (nullable) | Difference in stress levels | 4 |
| `sessionQuality` | String | Overall session quality | "Excellent", "Good", "Fair", "Needs Improvement" |

### userInputs Structure by Technique

#### 5-4-3-2-1 Method
```json
{
  "see": ["blue sky", "laptop", "coffee mug", "plant", "window"],
  "feel": ["soft chair", "cool air", "smooth desk", "warm cup"],
  "hear": ["birds chirping", "keyboard typing", "distant traffic"],
  "smell": ["coffee", "fresh air"],
  "taste": ["mint tea"],
  "totalInputs": 15
}
```

#### Texture Focus
```json
{
  "description": "The texture is smooth and cool...",
  "wordCount": 25,
  "charCount": 145
}
```

#### Mental Grounding
```json
{
  "lastPrompt": "Name 5 things that make you smile",
  "promptsViewed": 3
}
```

### Time of Day Auto-Detection
- **night**: 10 PM - 6 AM
- **morning**: 6 AM - 12 PM
- **afternoon**: 12 PM - 6 PM
- **evening**: 6 PM - 10 PM

### Session Quality Criteria (Grounding)
- **Excellent**: Completed, ≥5 minutes, 0 interruptions
- **Good**: Completed, ≥3 minutes, ≤1 interruption
- **Fair**: Completed, ≤3 interruptions
- **Needs Improvement**: Not completed or >3 interruptions

---

## 3. Users Collection

**Collection Path:** `users/{userId}/`

### User Profile Fields
```json
{
  "uid": "user_firebase_auth_id",
  "email": "user@example.com",
  "displayName": "User Name",
  "createdAt": "2025-10-27T14:30:00.000Z",
  "lastActive": "2025-10-27T14:30:00.000Z"
}
```

### User Subcollections
- `breathingExercises/` - User's breathing exercise history
- `groundingTechniques/` - User's grounding technique history

---

## Analytics & Insights Available

### Breathing Exercises Statistics
- Total exercises completed
- Total duration (minutes/hours)
- Total breathing rounds
- Average rounds per session
- Completion rate (%)
- Mood improvement rate (%)
- Current streak (consecutive days)
- Favorite technique (most used)
- Usage by technique
- Rounds by technique

### Grounding Techniques Statistics
- Total exercises completed
- Total duration (seconds/minutes)
- Average duration per session
- Completion rate (%)
- Mood improvement tracking
- Usage by technique
- Success patterns by:
  - Time of day
  - Environment type
  - Stress level changes

### Wellness Insights
- Daily activity tracking
- Weekly summaries
- Mood patterns over time
- Stress reduction trends
- Technique effectiveness comparison
- Personalized recommendations based on:
  - Most effective techniques
  - Best time of day for practice
  - Optimal session lengths

---

## Firebase Rules Recommendation

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Global collections (read-only for analytics)
    match /breathingExercises/{exerciseId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.resource.data.userId == request.auth.uid;
    }
    
    match /groundingTechniques/{exerciseId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.resource.data.userId == request.auth.uid;
    }
    
    // User-specific data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      
      match /breathingExercises/{exerciseId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      
      match /groundingTechniques/{exerciseId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

---

## Query Examples

### Get user's recent breathing exercises
```dart
final exercises = await breathingService.getUserExerciseHistory(limit: 10);
```

### Get today's exercises
```dart
final todayExercises = await breathingService.getTodayExercises();
```

### Get weekly summary
```dart
final weeklySummary = await breathingService.getWeeklySummary();
```

### Get statistics
```dart
final stats = await breathingService.getUserExerciseStats();
final groundingStats = await groundingService.getUserExerciseStats();
```

### Filter by technique
```dart
final boxBreathingExercises = await breathingService.getUserExerciseHistory(
  technique: "Box Breathing",
  limit: 20
);
```

---

## Future Enhancements (Recommended)

### Additional Fields to Consider

**Breathing Exercises:**
- `heartRateBefore` / `heartRateAfter` - Track physiological changes
- `breathingPattern` - Track specific breath patterns used
- `guidedAudioUsed` - Which audio guide was played
- `socialSharing` - Whether user shared their achievement
- `notes` - User's personal notes about the session
- `targetGoal` - What they wanted to achieve (sleep, focus, calm)

**Grounding Techniques:**
- `locationLat` / `locationLng` - Anonymous location data for context
- `weatherCondition` - External factors affecting mood
- `companionPresent` - Whether done alone or with someone
- `triggerEvent` - What prompted the exercise (panic, stress, etc.)
- `effectivenessRating` - User's 1-5 star rating

**Both:**
- `reminderUsed` - Whether they used app reminder
- `streakMilestone` - Achievement unlock (7-day streak, etc.)
- `badges` - Earned badges/achievements
- `privacyLevel` - Data sharing preferences

---

## 3. Mindfulness Meditation Collection

**Collection Path:** 
- Global: `mindfulnessSessions/`
- User-specific: `users/{userId}/mindfulnessSessions/`

### Fields

| Field Name | Type | Description | Example |
|------------|------|-------------|---------|
| `userId` | String | User's Firebase Auth UID | "abc123xyz456" |
| `userEmail` | String (nullable) | User's email address | "user@example.com" |
| `techniqueUsed` | String | Name of meditation technique | "Body Scan Meditation", "Mindful Walking", "Mindful Eating" |
| `startTime` | Timestamp | Session start timestamp | Firestore Timestamp |
| `endTime` | Timestamp | Session end timestamp | Firestore Timestamp |
| `durationMinutes` | Number | Planned session duration in minutes | 5, 10, 15, 20 |
| `actualDurationSeconds` | Number | Actual time meditated in seconds | 298 |
| `actualDurationMinutes` | Number | Actual time meditated in minutes (rounded) | 5 |
| `customDurationSet` | Boolean | Whether user set custom duration via clock | true/false |
| `backgroundSound` | String | Background sound selected | "Ocean Waves", "Rain", "none" |
| `voiceGuidanceEnabled` | Boolean | Whether voice guidance was enabled | true (always for these meditations) |
| `moodBefore` | String | User's mood before meditation | "Stressed", "Anxious", "Calm", etc. |
| `moodAfter` | String | User's mood after meditation | "Peaceful", "Calm", "Happy", etc. |
| `moodImprovement` | String | Mood change analysis | "Improved", "Declined", "Unchanged" |
| `reflectionNote` | String (nullable) | User's post-meditation reflection | "Felt very relaxed..." or null |
| `hasReflection` | Boolean | Whether user wrote a reflection | true/false |
| `completed` | Boolean | Whether session was completed | true/false |
| `completionRate` | Number | Percentage of session completed | 100.0, 75.5 |
| `pauseCount` | Number | Number of times user paused | 0, 1, 2 |
| `interrupted` | Boolean | Whether session had any pauses | true/false |
| `guidanceStepsCompleted` | Array<String> | List of guidance steps completed | ["Stand comfortably...", "Notice your weight..."] |
| `currentStepReached` | Number | Highest step index reached | 8 |
| `totalSteps` | Number | Total guidance steps available | 11 |
| `progressPercentage` | Number | Progress through guidance (rounded) | 73 |
| `sessionQuality` | String | Overall session quality rating | "Excellent", "Good", "Fair", "Needs Improvement" |
| `timestamp` | Timestamp | Firestore server timestamp | Firestore Timestamp |
| `sessionDate` | String (YYYY-MM-DD) | Date of meditation session | "2025-10-27" |
| `dayOfWeek` | String | Day of the week | "Monday", "Tuesday", etc. |
| `timeOfDay` | String | Time period of session | "morning", "afternoon", "evening", "night" |
| `deviceType` | String | Device used for meditation | "mobile", "web" |
| `appVersion` | String | App version used | "1.0.0" |

### Mood Rankings (Same as Breathing Exercises)
1. Peaceful (best)
2. Calm
3. Happy
4. Focused
5. Energized
6. Neutral
7. Tired
8. Sad
9. Anxious
10. Stressed
11. Overwhelmed (worst)

### Session Quality Calculation

Quality score (0-100) based on:
- **Completion (40 points)**: Full completion = 40, partial = proportional
- **Duration (20 points)**: 
  - ≥90% of planned duration = 20 points
  - ≥70% = 15 points
  - ≥50% = 10 points
- **Minimal Interruptions (20 points)**:
  - 0 pauses = 20 points
  - 1-2 pauses = 10 points
  - 3-4 pauses = 5 points
- **Mood Improvement (20 points)**:
  - Improved = 20 points
  - Unchanged = 10 points
  - Declined = 0 points

**Quality Ratings:**
- **Excellent**: 85-100 points
- **Good**: 70-84 points
- **Fair**: 50-69 points
- **Needs Improvement**: 0-49 points

### Time of Day Classification
- **morning**: 5:00 AM - 11:59 AM
- **afternoon**: 12:00 PM - 4:59 PM
- **evening**: 5:00 PM - 8:59 PM
- **night**: 9:00 PM - 4:59 AM

### Meditation Techniques
1. **Body Scan Meditation**: Progressive relaxation through body awareness
2. **Mindful Walking**: Moving meditation with step-by-step awareness
3. **Mindful Eating**: Sensory awareness practice with food

### Statistics Tracked
- Total sessions
- Total minutes meditated
- Average session length
- Completion rate
- Mood improvement rate
- Favorite technique (most used)
- Current streak (consecutive days)
- Longest streak
- Reflection rate (% of sessions with reflections)
- Total reflections written

### Example Query (Get user's meditation history)
```javascript
const sessions = await db.collection('users')
  .doc(userId)
  .collection('mindfulnessSessions')
  .orderBy('timestamp', 'desc')
  .limit(10)
  .get();
```

### Example Query (Get weekly summary)
```javascript
const oneWeekAgo = new Date();
oneWeekAgo.setDate(oneWeekAgo.getDate() - 7);

const weeklySessions = await db.collection('users')
  .doc(userId)
  .collection('mindfulnessSessions')
  .where('startTime', '>=', oneWeekAgo)
  .get();
```

---

## Data Privacy & Compliance

- All sensitive data stored in user-specific subcollections
- User ID always included for data ownership
- Easy data export for GDPR compliance
- Delete methods available for data removal
- No personally identifiable information in mood/technique data
- Anonymized global analytics possible while maintaining user privacy

