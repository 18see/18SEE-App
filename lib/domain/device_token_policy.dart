/// FCM tokens are stored only after sign-in, and never for an empty token.
bool shouldStoreDeviceToken({required bool signedIn, required String? token}) {
  return signedIn && token != null && token.trim().isNotEmpty;
}
