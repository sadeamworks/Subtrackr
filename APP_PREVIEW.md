# SubTrackr - App Preview & User Flow

## 📱 App Overview

SubTrackr is a subscription management app that helps users track subscriptions, avoid forgotten renewals, and save money through deal suggestions.

## 🎨 Design Philosophy

- **Minimalist**: Clean, uncluttered interface
- **Calming Colors**: Blues and greens for a peaceful experience
- **Dark Mode**: Full support for system theme
- **Accessible**: High contrast, clear typography

## 📲 Screen Flow

### First Launch Flow
```
Onboarding Screen 1
    ↓
Onboarding Screen 2
    ↓
Onboarding Screen 3
    ↓
Dashboard (Home)
```

### Main Navigation
```
Dashboard (Home)
├── Add Subscription → Add/Edit Screen
├── Subscription Card → Detail Screen
├── Calendar Icon → Calendar Screen
└── Settings Icon → Settings Screen
    └── Premium → Premium Upgrade Screen
```

## 🖼️ Screen Previews

### 1. Onboarding Screens

**Screen 1: Track Your Subscriptions**
- Icon: 📱 Subscriptions icon
- Title: "Track Your Subscriptions"
- Description: "Never forget to cancel a free trial again. Keep all your subscriptions in one place."
- Action: "Next" button

**Screen 2: Smart Reminders**
- Icon: 🔔 Notifications icon
- Title: "Smart Reminders"
- Description: "Get notified before your subscriptions renew or trials end."
- Action: "Next" button

**Screen 3: Save Money**
- Icon: 💰 Savings icon
- Title: "Save Money"
- Description: "See your spending at a glance and discover better deals."
- Action: "Get Started" button

---

### 2. Dashboard (Home Screen)

**Layout:**
```
┌─────────────────────────────────┐
│  SubTrackr          [📅] [⚙️]  │ ← App Bar
├─────────────────────────────────┤
│                                   │
│  Monthly Spending                 │
│  $127.50                          │ ← Large amount
│                                   │
│  [Pie Chart]                      │ ← Category breakdown
│  Streaming: $45.00                │
│  Productivity: $32.50             │
│  ...                              │
│                                   │
├─────────────────────────────────┤
│  Upcoming Renewals                │
│                                   │
│  ┌─────────────────────────┐    │
│  │ Netflix                  │    │
│  │ $15.99/mo  • Streaming   │    │
│  │ Renews Jan 25 (3 days)  │    │ ← Subscription Card
│  └─────────────────────────┘    │
│                                   │
│  ┌─────────────────────────┐    │
│  │ Spotify                 │    │
│  │ $9.99/mo  • Music       │    │
│  │ Renews Jan 28 (6 days)  │    │
│  └─────────────────────────┘    │
│                                   │
├─────────────────────────────────┤
│  All Subscriptions                │
│                                   │
│  [List of all subscriptions]     │
│                                   │
└─────────────────────────────────┘
                                    │
                    [+ Add Subscription] ← FAB
```

**Features:**
- Monthly spending total (large, prominent)
- Category breakdown pie chart
- Upcoming renewals (next 7 days)
- All subscriptions list
- Floating action button to add subscription

---

### 3. Add/Edit Subscription Screen

**Layout:**
```
┌─────────────────────────────────┐
│  ← Add Subscription              │ ← App Bar
├─────────────────────────────────┤
│                                   │
│  Service Name *                   │
│  [Netflix                    ]    │ ← Text field
│                                   │
│  Category *                       │
│  [Streaming ▼]                    │ ← Dropdown
│                                   │
│  Cost *        Billing *         │
│  [$ 15.99]    [Monthly ▼]        │ ← Two fields
│                                   │
│  Start Date                       │
│  [Jan 1, 2024        📅]         │ ← Date picker
│                                   │
│  Renewal Date                     │
│  [Feb 1, 2024        📅]          │
│                                   │
│  ☑ Has Free Trial                │ ← Toggle
│                                   │
│  Trial End Date                   │
│  [Jan 8, 2024        📅]          │
│                                   │
│  Payment Method Type              │
│  [card                        ]   │
│                                   │
│  Last 4 Digits (optional)          │
│  [1234                       ]    │
│                                   │
│  Usage Notes (optional)           │
│  [How often do you use this?]    │ ← Multi-line
│                                   │
│  [        Add Subscription       ]│ ← Button
│                                   │
└─────────────────────────────────┘
```

**Features:**
- Form validation
- Date pickers for dates
- Category dropdown
- Billing cycle selection
- Optional trial tracking
- Payment method details

---

### 4. Subscription Detail Screen

**Layout:**
```
┌─────────────────────────────────┐
│  ← Netflix              [✏️]     │ ← App Bar
├─────────────────────────────────┤
│                                   │
│  ┌─────────────────────────┐    │
│  │ $15.99          Streaming│    │ ← Info Card
│  │                          │    │
│  │ Billing Cycle: MONTHLY  │    │
│  │ Start Date: Jan 1, 2024 │    │
│  │ Next Renewal: Feb 1, 2024│    │
│  │ Trial Ends: Jan 8, 2024 │    │
│  │ Payment: CARD •••• 1234  │    │
│  │                          │    │
│  │ Usage Notes:             │    │
│  │ Watch daily              │    │
│  └─────────────────────────┘    │
│                                   │
│  ┌─────────────────────────┐    │
│  │ 🚫 Cancellation Guide    │    │
│  │                          │    │
│  │ 1. Go to Account Settings│    │ ← Step-by-step
│  │    Visit netflix.com...  │    │
│  │                          │    │
│  │ 2. Navigate to Membership│    │
│  │    Click on "Membership...│    │
│  │                          │    │
│  │ 3. Cancel Membership     │    │
│  │    Click "Cancel..."     │    │
│  │                          │    │
│  │ [Open Website]          │    │ ← Button
│  └─────────────────────────┘    │
│                                   │
│  ┌─────────────────────────┐    │
│  │ 🏷️ Deal Suggestions     │    │
│  │                          │    │
│  │ • Hulu                   │    │
│  │   Similar content...     │    │
│  │   [Open →]              │    │
│  │                          │    │
│  │ • Disney+                │    │
│  │   Great for families... │    │
│  │   [Open →]              │    │
│  └─────────────────────────┘    │
│                                   │
└─────────────────────────────────┘
```

**Features:**
- Complete subscription details
- Cancellation step-by-step guide
- Deal suggestions with links
- Edit button in app bar

---

### 5. Calendar Screen

**Layout:**
```
┌─────────────────────────────────┐
│  ← Calendar                     │ ← App Bar
├─────────────────────────────────┤
│                                   │
│  [Month View Calendar]            │ ← Table calendar
│                                   │
│  • Days with renewals marked     │
│  • Color-coded by category       │
│  • Tap day to see events         │
│                                   │
├─────────────────────────────────┤
│  Selected Day: Jan 25, 2024      │
│                                   │
│  ┌─────────────────────────┐    │
│  │ 🔄 Netflix              │    │ ← Event list
│  │    Renewal date         │    │
│  └─────────────────────────┘    │
│                                   │
│  ┌─────────────────────────┐    │
│  │ ⏰ Spotify (Trial)      │    │
│  │    Trial ends           │    │
│  └─────────────────────────┘    │
│                                   │
└─────────────────────────────────┘
```

**Features:**
- Month view calendar
- Color-coded events
- Tap day to see events
- Trial vs renewal indicators

---

### 6. Settings Screen

**Layout:**
```
┌─────────────────────────────────┐
│  ← Settings                     │ ← App Bar
├─────────────────────────────────┤
│                                   │
│  ┌─────────────────────────┐    │
│  │ ⭐ Upgrade to Premium   │    │ ← Premium card
│  │ Unlimited subscriptions │    │
│  │ [→]                     │    │
│  └─────────────────────────┘    │
│                                   │
│  ───────────────────────────────│
│                                   │
│  🔔 Notifications        [ON]    │ ← Toggle
│     Enable reminder notifications│
│                                   │
│  💵 Currency              USD →  │ ← Selection
│                                   │
│  ───────────────────────────────│
│                                   │
│  ℹ️ About                        │
│     Version 1.0.0                │
│                                   │
│  🔒 Privacy Policy          →    │
│                                   │
│  📄 Terms of Service        →    │
│                                   │
└─────────────────────────────────┘
```

**Features:**
- Premium upgrade prompt
- Notification toggle
- Currency selection
- About information
- Legal links

---

### 7. Premium Upgrade Screen

**Layout:**
```
┌─────────────────────────────────┐
│  ← Upgrade to Premium            │ ← App Bar
├─────────────────────────────────┤
│                                   │
│  ┌─────────────────────────┐    │
│  │                         │    │
│  │      ⭐                 │    │ ← Gradient header
│  │  SubTrackr Premium      │    │
│  │  Unlimited subscriptions│    │
│  │  and advanced features  │    │
│  │                         │    │
│  └─────────────────────────┘    │
│                                   │
│  Features:                        │
│                                   │
│  ✅ Unlimited Subscriptions      │
│     Track as many as you need    │
│                                   │
│  ✅ Cloud Sync                   │
│     Sync across all devices      │
│                                   │
│  ✅ Advanced Analytics           │
│     Detailed spending insights   │
│                                   │
│  ✅ Ad-Free Experience          │
│     Enjoy without interruptions  │
│                                   │
│  ┌─────────────────────────┐    │
│  │ Monthly                 │    │
│  │ $4.99                   │    │
│  │ [Subscribe]             │    │
│  └─────────────────────────┘    │
│                                   │
│  ┌─────────────────────────┐    │
│  │ Annual ⭐ Best Value    │    │ ← Highlighted
│  │ $29.99                  │    │
│  │ Save 50%                │    │
│  │ [Subscribe]             │    │
│  └─────────────────────────┘    │
│                                   │
└─────────────────────────────────┘
```

**Features:**
- Feature list
- Monthly and annual pricing
- Savings calculation
- Subscribe buttons

---

## 🎯 User Flows

### Adding a Subscription
1. Tap "+" button on dashboard
2. Fill in subscription form
3. Set renewal date
4. Optionally add trial end date
5. Tap "Add"
6. Reminders automatically scheduled
7. Returns to dashboard

### Viewing Spending
1. Open dashboard
2. See monthly total at top
3. View category breakdown (pie chart)
4. Scroll to see upcoming renewals
5. Tap calendar icon for calendar view

### Managing Reminders
1. Add/edit subscription
2. Set renewal date
3. App automatically schedules:
   - 7 days before
   - 3 days before
   - 1 day before
4. Receive push notifications

### Canceling a Subscription
1. Open subscription detail
2. Scroll to "Cancellation Guide"
3. Follow step-by-step instructions
4. Tap "Open Website" for direct link
5. Complete cancellation on service website

---

## 🎨 Design Elements

### Colors
- **Primary**: Blue (#2196F3)
- **Secondary**: Green (#4CAF50)
- **Background Light**: #F5F5F5
- **Background Dark**: #121212
- **Error**: Red (#E53935)
- **Warning**: Orange (#FF9800)

### Typography
- **Display Large**: 32px, Bold
- **Display Medium**: 24px, Bold
- **Body Large**: 16px
- **Body Medium**: 14px
- **Body Small**: 12px

### Components
- **Cards**: Rounded corners (12px), elevation
- **Buttons**: Rounded (8px), primary color
- **Inputs**: Filled, rounded borders
- **Icons**: Material Design icons

---

## 📊 Data Visualization

### Spending Chart
- **Type**: Pie chart
- **Shows**: Category breakdown
- **Colors**: Different color per category
- **Legend**: Category name + amount
- **Location**: Dashboard

### Calendar
- **Type**: Month view table
- **Shows**: Renewal dates, trial ends
- **Colors**: Category-based
- **Interaction**: Tap day to see events
- **Location**: Calendar screen

---

## 🔔 Notification Examples

### Renewal Reminder (7 days)
```
Title: Netflix renews soon!
Body: Your subscription renews on Feb 1, 2024
```

### Renewal Reminder (1 day)
```
Title: Netflix renews tomorrow!
Body: Your subscription will charge $15.99 tomorrow
```

### Trial End Reminder
```
Title: Netflix trial ends soon!
Body: Your trial ends on Jan 8, 2024
```

---

## 🎭 Empty States

### No Subscriptions
- Large inbox icon
- "No Subscriptions Yet"
- "Start tracking by adding your first one!"
- "+ Add Subscription" button

### No Upcoming Renewals
- Calendar icon
- "No upcoming renewals"
- "You're all set for the next 7 days"

---

## ✨ Key Interactions

1. **Pull to Refresh**: Dashboard refreshes subscription list
2. **Swipe Actions**: (Future) Swipe to delete subscription
3. **Long Press**: (Future) Quick actions menu
4. **Tap Card**: Navigate to detail screen
5. **FAB**: Quick add subscription

---

## 📱 Platform-Specific

### Android
- Material Design 3
- Bottom navigation (optional)
- System back button support
- Android notification channels

### iOS
- Cupertino design elements
- iOS-style date pickers
- Native calendar integration
- iOS notification permissions

---

This preview shows the complete user experience of SubTrackr! 🚀
