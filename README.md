A flutter Android app (BLE Client) to communicate with an ESP32 device (BLE Server) over Bluetooth Low Energy (BLE). The app allows users to connect to the ESP32, read characteristics, and send commands.

# BLE Server
This project includes an ESP32 sketch `esp32/esp32.ino` that sets up a BLE server. The server advertises itself and allows clients to connect and interact with it. The ESP32 can send notifications and respond to commands from the connected client.


# BLE Client
The Flutter app acts as a BLE client. It scans for available BLE devices, connects to the ESP32 server, reads its characteristics, and allows users to send commands. The app uses the `flutter_blue_plus` package for BLE communication.

# Testing Android App
The Android emulator could not be used for BLE testing, so the test done using physical devices. The app was tested on a real Android device with BLE support.

# Setup
1. **ESP32 Setup**: Upload the sketch in `esp32/esp32.ino` to your ESP32 device using the Arduino IDE.
2. **Flutter Setup**: Ensure you have Flutter installed and set up on your machine.
3. **Dependencies**: Run `flutter pub get` to install the required dependencies.
4. **Android Permissions**: Ensure your Android app has the necessary permissions for Bluetooth operations. The `AndroidManifest.xml` file includes the required permissions.
5. **Build and Run**: Use `flutter build apk` to build apk and run the app on your Android device.

<img src="./screenshot/img3.jpg" width="240" />
<img src="./screenshot/img2.jpg" width="240" />

<img src="./screenshot/img4.png" width="500" />

<img src="./screenshot/img1.jpg" width="240" />