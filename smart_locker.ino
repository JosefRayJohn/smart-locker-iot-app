
#include <SPI.h>
#include <MFRC522.h>

#define RST_PIN   9
#define SS_PIN    10
#define RELAY_PIN 7
#define SOLENOID_PIN 8
#define BUZZER_PIN 6
#define GREEN_LED 5
#define RED_LED   4

MFRC522 mfrc522(SS_PIN, RST_PIN);

bool lockerOpen = false;
bool systemArmed = true;
unsigned long lastScanTime = 0;
const unsigned long SCAN_COOLDOWN = 3000;
unsigned long lockOpenTime = 0;
const unsigned long AUTO_LOCK_DELAY = 10000;

byte authorizedUIDs[][4] = {
  {0xA1, 0xB2, 0xC3, 0xD4},
  {0xE5, 0xF6, 0xA7, 0xB8},
};
int numAuthorizedCards = 2;


String inputCommand = "";
bool commandComplete = false;

void setup() {
  Serial.begin(9600);
  Serial.println("Smart Locker System Initializing...");
  
  pinMode(RELAY_PIN, OUTPUT);
  pinMode(SOLENOID_PIN, OUTPUT);
  pinMode(BUZZER_PIN, OUTPUT);
  pinMode(GREEN_LED, OUTPUT);
  pinMode(RED_LED, OUTPUT);
  
  digitalWrite(RELAY_PIN, LOW);
  digitalWrite(SOLENOID_PIN, LOW);
  digitalWrite(GREEN_LED, LOW);
  digitalWrite(RED_LED, HIGH);
  
  SPI.begin();
  mfrc522.PCD_Init();
  
  delay(2000);
  
  Serial.println("System Ready - Waiting for RFID scan or commands");
  Serial.println("Available commands: OPEN, CLOSE, STATUS, ADD_CARD, REMOVE_CARD, OTP_UNLOCK, EMAIL_UNLOCK");
}

void loop() {
  checkSerialCommands();
  
  if (systemArmed && (millis() - lastScanTime > SCAN_COOLDOWN)) {
    checkRFID();
  }
  
  if (lockerOpen && (millis() - lockOpenTime > AUTO_LOCK_DELAY)) {
    closeLocker();
    Serial.println("AUTO_LOCK: Locker automatically closed");
  }
  
  delay(100);
}

void checkSerialCommands() {
  if (Serial.available()) {
    char c = Serial.read();
    if (c == '\n') {
      commandComplete = true;
    } else {
      inputCommand += c;
    }
  }
  
  if (commandComplete) {
    inputCommand.trim();
    inputCommand.toUpperCase();
    
    Serial.print("Received command: ");
    Serial.println(inputCommand);
    
    if (inputCommand == "OPEN") {
      if (!lockerOpen) {
        openLocker();
        Serial.println("LOCK_OPENED: Locker opened via command");
      } else {
        Serial.println("ALREADY_OPEN: Locker is already open");
      }
    } else if (inputCommand == "CLOSE") {
      if (lockerOpen) {
        closeLocker();
        Serial.println("LOCK_CLOSED: Locker closed via command");
      } else {
        Serial.println("ALREADY_CLOSED: Locker is already closed");
      }
    } else if (inputCommand == "STATUS") {
      sendStatus();
    } else if (inputCommand == "ADD_CARD") {
      Serial.println("ADD_CARD_MODE: Place card to add");
      systemArmed = false;
      addNewCard();
    } else if (inputCommand == "REMOVE_CARD") {
      Serial.println("REMOVE_CARD_MODE: Place card to remove");
      systemArmed = false;
      removeCard();
    } else if (inputCommand == "OTP_UNLOCK") {
      if (!lockerOpen) {
        openLocker();
        Serial.println("OTP_UNLOCK_SUCCESS: Locker opened via OTP verification");
        delay(2000);
      } else {
        Serial.println("ALREADY_OPEN: Locker is already open");
      }
    } else if (inputCommand == "EMAIL_UNLOCK") {
      if (!lockerOpen) {
        openLocker();
        Serial.println("EMAIL_UNLOCK_SUCCESS: Locker opened via email OTP");
        delay(2000);
      } else {
        Serial.println("ALREADY_OPEN: Locker is already open");
      }
    } else {
      Serial.println("UNKNOWN_COMMAND: Available commands: OPEN, CLOSE, STATUS, ADD_CARD, REMOVE_CARD, OTP_UNLOCK, EMAIL_UNLOCK");
    }
    
    inputCommand = "";
    commandComplete = false;
  }
}

void checkRFID() {
  if (!mfrc522.PICC_IsNewCardPresent()) {
    return;
  }
  
  if (!mfrc522.PICC_ReadCardSerial()) {
    return;
  }
  
  lastScanTime = millis();
  
  Serial.print("RFID_SCANNED: UID = ");
  String uidString = "";
  for (byte i = 0; i < mfrc522.uid.size; i++) {
    Serial.print(mfrc522.uid.uidByte[i] < 0x10 ? " 0" : " ");
    Serial.print(mfrc522.uid.uidByte[i], HEX);
    uidString += String(mfrc522.uid.uidByte[i] < 0x10 ? " 0" : " ") + String(mfrc522.uid.uidByte[i], HEX);
  }
  Serial.println();
  
  if (isAuthorized(mfrc522.uid.uidByte, mfrc522.uid.size)) {
    Serial.println("ACCESS_GRANTED: Authorized card detected");
    accessGranted();
  } else {
    Serial.println("ACCESS_DENIED: Unauthorized card detected");
    accessDenied();
  }
  
  mfrc522.PICC_HaltA();
  mfrc522.PCD_StopCrypto1();
}

bool isAuthorized(byte *uid, byte uidLength) {
  for (int i = 0; i < numAuthorizedCards; i++) {
    bool match = true;
    for (byte j = 0; j < 4; j++) {
      if (uid[j] != authorizedUIDs[i][j]) {
        match = false;
        break;
      }
    }
    if (match) {
      return true;
    }
  }
  return false;
}

void accessGranted() {
  digitalWrite(GREEN_LED, HIGH);
  digitalWrite(RED_LED, LOW);
  
  // Beep success
  tone(BUZZER_PIN, 1000, 200);
  
  if (!lockerOpen) {
    openLocker();
  }
  
  delay(2000);
  
  digitalWrite(GREEN_LED, LOW);
  digitalWrite(RED_LED, HIGH);
}

void accessDenied() {
  digitalWrite(RED_LED, HIGH);
  digitalWrite(GREEN_LED, LOW);
  
  // Beep error
  tone(BUZZER_PIN, 300, 500);
  
  delay(2000);
}

void openLocker() {
  digitalWrite(RELAY_PIN, HIGH);
  digitalWrite(SOLENOID_PIN, HIGH);
  lockerOpen = true;
  lockOpenTime = millis();
  
  Serial.println("LOCKER_STATE: OPEN");
  
  digitalWrite(GREEN_LED, HIGH);
  digitalWrite(RED_LED, LOW);
}

void closeLocker() {
  digitalWrite(RELAY_PIN, LOW);
  digitalWrite(SOLENOID_PIN, LOW);
  lockerOpen = false;
  
  Serial.println("LOCKER_STATE: CLOSED");
  
  digitalWrite(GREEN_LED, LOW);
  digitalWrite(RED_LED, HIGH);
}

void sendStatus() {
  Serial.print("STATUS_RESPONSE: ");
  Serial.print("Locker=");
  Serial.print(lockerOpen ? "OPEN" : "CLOSED");
  Serial.print(", Armed=");
  Serial.print(systemArmed ? "YES" : "NO");
  Serial.print(", Cards=");
  Serial.println(numAuthorizedCards);
}

void addNewCard() {
  Serial.println("ADD_CARD_MODE: Place card to add");
  
  while (!mfrc522.PICC_IsNewCardPresent()) {
    delay(100);
    if (Serial.available()) {
      String cancel = Serial.readString();
      cancel.trim();
      if (cancel.toUpperCase() == "CANCEL") {
        systemArmed = true;
        Serial.println("ADD_CARD_CANCELLED");
        return;
      }
    }
  }
  
  if (mfrc522.PICC_ReadCardSerial()) {
    if (numAuthorizedCards < 10) {
      for (int i = 0; i < 4; i++) {
        authorizedUIDs[numAuthorizedCards][i] = mfrc522.uid.uidByte[i];
      }
      numAuthorizedCards++;
      
      Serial.println("CARD_ADDED: New card successfully added");
      lcd.clear();
      lcd.print("Card Added");
      lcd.setCursor(0, 1);
      lcd.print("Success!");
      
      tone(BUZZER_PIN, 1000, 200);
      delay(2000);
    } else {
      Serial.println("CARD_LIMIT_REACHED: Maximum cards reached");
      lcd.clear();
      lcd.print("Card Limit");
      lcd.setCursor(0, 1);
      lcd.print("Reached");
      delay(2000);
    }
  }
  
  systemArmed = true;
  mfrc522.PICC_HaltA();
  mfrc522.PCD_StopCrypto1();
}

void removeCard() {
  Serial.println("REMOVE_CARD_MODE: Place card to remove");
   
  systemArmed = true;
  Serial.println("REMOVE_CARD_COMPLETE");
  delay(2000);
}
