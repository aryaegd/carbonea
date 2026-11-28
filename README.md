# carbonéa

carbonéa is a Flutter mobile app that tracks how you get around and shows how much carbon you avoided by not driving. Pick a way of moving (walking, cycling or bus), start an activity, and the app follows your route on a map and records the distance, duration, calories burned and carbon reduced.

Built as a university course project (PAB, semester 5). No longer actively developed.

## Features

- **Activity tracking:** live route on Google Maps with real-time distance, duration, calories and carbon saved
- **Movement methods:** walking, cycling and bus
- **Dashboard:** total carbon prevented, distance per category, health impact and charts of your stats
- **Weekly challenges:** distance targets per movement method, with progress per participant
- **Rewards and ranks:** points earned from activities unlock ranks and rewards
- **Accounts:** email and password sign-up and login

## Tech stack

- [Flutter](https://flutter.dev) (Dart)
- [Firebase Authentication](https://firebase.google.com/docs/auth) for login
- [Cloud Firestore](https://firebase.google.com/docs/firestore) for user stats, journeys and weekly challenges
- [google_maps_flutter](https://pub.dev/packages/google_maps_flutter) for the live route map
- [geolocator](https://pub.dev/packages/geolocator) for location and distance tracking
- [fl_chart](https://pub.dev/packages/fl_chart) for charts

## Project structure

```
lib/
  main.dart          app entry point
  screens/           login, signup, dashboard and activity screens
  widgets/           UI components
  services/          Firebase, activity tracking, weekly challenges
  models/ utils/     data models and helpers
assets/              fonts, images, map style, sample data
```
