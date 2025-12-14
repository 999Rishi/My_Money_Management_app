# App Icon Instructions

To change the app icon:

1. Create your custom app icon (minimum 1024x1024 pixels)
2. Save it as `app_icon.png` in this directory
3. For Android adaptive icons, also create:
   - `app_icon_foreground.png` (foreground layer)
   - Optionally `app_icon_background.png` (background layer)

4. Run the following command to generate the icons:
   ```
   flutter pub run flutter_launcher_icons
   ```

5. Rebuild your app:
   ```
   flutter build apk --release
   ```

The app icon will be updated for both Android and iOS platforms.