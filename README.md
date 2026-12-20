## Laboratoriska vezba 3: Firebase, omileni i notifikacii

### Dodadeni funkcionalnosti
- **Omileni recepti:** srce na sekoja kartica; omilenite se cuvaat vo Cloud Firestore (kolekcija `favorites`) i imaat poseben ekran
- **Firebase:** proektot e povrzan preku FlutterFire (`firebase_core`, `cloud_firestore`)
- **Notifikacii:**
  - lokalna dnevna notifikacija so izbor na vreme (`flutter_local_notifications`)
  - Firebase Cloud Messaging push preku tema `daily_recipe` (`firebase_messaging`)
  - klik na notifikacija otvora random recept

### Screenshots
![Omileni na kartickite](screenshots/favorites_hearts.png)
![Ekran so omileni](screenshots/favorites_screen.png)
![Meni za notifikacii](screenshots/notification_sheet.png)
![Izbor na vreme](screenshots/time_picker.png)
![Lokalna notifikacija](screenshots/local_notification.png)
![Firebase push](screenshots/firebase_push.png)
![Firestore](screenshots/firestore.png)

### Nova struktura
```
lib/
├── services/    favorites_service.dart, notification_service.dart
├── screens/     favorites_screen.dart
└── widgets/     notification_sheet.dart
```