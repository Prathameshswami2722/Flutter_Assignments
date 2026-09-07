# Assignment 4 — Responsive Flutter Dashboard

---

## Page 1 — Project overview

### Purpose

This project is a responsive Flutter dashboard for presenting business data in a clear, modern layout. It demonstrates how the same interface can adapt from a small phone screen to a wide desktop display.

### Main screens

- **Home:** Welcome banner, summary cards, sales performance, quick actions, and recent orders.
- **Stats:** Conversion, average order, returning-customer, and refund metrics, followed by traffic-channel data.
- **Profile:** Basic account information and settings entries.

### Flutter widgets used

| Widget | Use in the project |
| --- | --- |
| `ListView` | Scrolls each page vertically. |
| `GridView` | Lays out action and metric cards. |
| `MediaQuery` | Detects device width for responsive layouts. |
| `Expanded` / `Flexible` | Shares space between summary cards and page content. |
| `NavigationBar` / `NavigationRail` | Provides mobile and desktop navigation. |

---

## Page 2 — Responsive design

The layout changes at useful screen widths instead of simply shrinking every element.

| Screen size | Layout behaviour |
| --- | --- |
| Compact phone (below 440 px) | Summary cards stack vertically for easy reading. |
| Phone and tablet | Bottom navigation and a two-column action grid are used. |
| Desktop (above 760 px) | Navigation moves to a side rail, the grid has four columns, and an additional customer metric appears. |

Desktop content is limited to a readable maximum width so that cards do not stretch too far on large monitors. Cards use consistent rounded corners, light surfaces, and a purple accent to make related information easy to scan.

### Interactive elements

- The navigation switches between Home, Stats, and Profile pages.
- The period chip opens a menu for Today, This week, or This month.
- Quick-action cards display a confirmation message when tapped.

---

## Page 3 — Features and run instructions

### Dashboard data

The Home screen highlights total revenue, new orders, and customers. A seven-day performance chart and 72% monthly-goal indicator provide a quick view of progress. The Stats page adds channel traffic and detailed business metrics.

### Run the app

1. Open the project folder in VS Code or Android Studio.
2. Fetch packages with `flutter pub get`.
3. Start an emulator, browser, or connected device.
4. Run `flutter run`.

### Verification

The project was checked with:

```bash
flutter analyze
flutter test
```

Both checks pass successfully.

---

## Screenshots

### Home dashboard — overview

![Home dashboard overview](screenshots/home-overview.png)

### Home dashboard — actions and recent orders

![Home dashboard actions and orders](screenshots/home-actions-orders.png)

### Analytics / Stats page

![Analytics page](screenshots/analytics-page.png)
